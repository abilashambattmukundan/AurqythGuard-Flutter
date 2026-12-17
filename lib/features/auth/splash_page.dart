import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_data.dart';
import '../../core/theme/app_theme.dart';
import '../../core/notifications/push_registration_service.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});
  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}
class _SplashPageState extends ConsumerState<SplashPage> {
  @override
  void initState() { super.initState(); _resolve(); }
  Future<void> _resolve() async {
    final store = ref.read(sessionStoreProvider);
    final token = await store.readAccessToken();
    final refreshToken = await store.readRefreshToken();
    if ((token == null || token.isEmpty) && (refreshToken == null || refreshToken.isEmpty)) {
      if (mounted) context.go('/login');
      return;
    }
    try {
      if (await store.biometricEnabled()) {
        final auth = LocalAuthentication();
        final supported = await auth.isDeviceSupported() && await auth.canCheckBiometrics;
        final unlocked = supported && await auth.authenticate(localizedReason: 'Unlock your AurqythGuard employee workspace', options: const AuthenticationOptions(biometricOnly: true, stickyAuth: true));
        if (!unlocked) { if (mounted) context.go('/login'); return; }
      }
      // If the access token is missing but a refresh token remains, this
      // protected request triggers the same single-flight refresh flow.
      await ref.read(apiRepositoryProvider).get('/identity/me');
      await PushRegistrationService.register(ref.read(dioProvider));
      if (mounted) context.go('/home');
    } catch (_) {
      await ref.read(sessionStoreProvider).clear();
      if (mounted) context.go('/login');
    }
  }
  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(Icons.shield_outlined, color: AppColors.cyan, size: 48),
      SizedBox(height: 14),
      Text('AURQYTH GUARD', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2)),
      SizedBox(height: 18),
      SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.cyan)),
    ])),
  );
}
