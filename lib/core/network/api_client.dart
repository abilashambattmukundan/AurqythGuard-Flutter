import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../config/app_config.dart';
import '../storage/session_store.dart';
import 'demo_api_interceptor.dart';

final sessionStoreProvider = Provider<SessionStore>((ref) => SessionStore());

final dioProvider = Provider<Dio>((ref) {
  AppConfig.validateRuntimeConfig();
  final store = ref.watch(sessionStoreProvider);
  final dio = Dio(BaseOptions(
    baseUrl: AppConfig.apiBaseUrl,
    connectTimeout: AppConfig.connectTimeout,
    receiveTimeout: AppConfig.receiveTimeout,
    headers: {
      'Accept': 'application/json',
      'X-Client-Type': 'mobile',
    },
  ));

  if (AppConfig.demoMode) {
    dio.interceptors.add(DemoApiInterceptor());
  } else {
    Future<bool>? refreshInFlight;
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await store.readAccessToken();
        if (token != null && token.isNotEmpty) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
      onError: (error, handler) async {
        final path = error.requestOptions.path;
        final isAuthEndpoint = path.endsWith('/identity/login') ||
            path.endsWith('/identity/refresh') ||
            path.endsWith('/identity/password-reset/request') ||
            path.endsWith('/identity/password-reset/complete') ||
            path.endsWith('/identity/invitations/accept');
        if (error.response?.statusCode != 401 || isAuthEndpoint) {
          handler.next(error);
          return;
        }

        if (error.requestOptions.extra['authRetried'] == true) {
          await store.clear();
          handler.next(error);
          return;
        }

        try {
          refreshInFlight ??= _refreshMobileSession(dio, store).whenComplete(() {
            refreshInFlight = null;
          });
          final refreshed = await refreshInFlight!;
          if (refreshed) {
            final request = error.requestOptions;
            request.extra['authRetried'] = true;
            final token = await store.readAccessToken();
            if (token == null || token.isEmpty) throw StateError('Refreshed access token is missing.');
            request.headers['Authorization'] = 'Bearer $token';
            handler.resolve(await dio.fetch(request));
            return;
          }
        } catch (_) {
          // The session is cleared below when rotation fails or replay is rejected.
        }

        await store.clear();
        handler.next(error);
      },
    ));
  }
  return dio;
});

Future<bool> _refreshMobileSession(Dio dio, SessionStore store) async {
  final refreshToken = await store.readRefreshToken();
  if (refreshToken == null || refreshToken.isEmpty) return false;
  try {
    final response = await dio.post(
      '/identity/refresh',
      data: {'refreshToken': refreshToken},
      options: Options(
        headers: const {'X-Client-Type': 'mobile'},
        extra: const {'skipAuthRefresh': true},
      ),
    );
    final data = Map<String, dynamic>.from(response.data as Map);
    final accessToken = data['accessToken']?.toString();
    final rotatedRefreshToken = data['refreshToken']?.toString();
    if (accessToken == null || accessToken.isEmpty ||
        rotatedRefreshToken == null || rotatedRefreshToken.isEmpty) {
      return false;
    }
    await store.saveTokens(token: accessToken, refreshToken: rotatedRefreshToken);
    return true;
  } catch (_) {
    return false;
  }
}
