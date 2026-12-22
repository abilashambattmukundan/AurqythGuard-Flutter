import 'package:dio/dio.dart';
import 'api_client.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

List<Map<String, dynamic>> recordsFrom(dynamic data) {
  if (data is List) return data.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
  if (data is Map) {
    for (final key in ['items', 'data', 'results', 'records']) {
      final value = data[key];
      if (value is List) return value.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
    }
  }
  return [];
}
String fieldValue(Map<String, dynamic> row, List<String> keys, {String fallback = '—'}) {
  for (final key in keys) {
    final value = row[key];
    if (value != null && value.toString().trim().isNotEmpty) return value.toString();
  }
  return fallback;
}
final apiRepositoryProvider = Provider<ApiRepository>((ref) => ApiRepository(ref.watch(dioProvider)));
class ApiRepository {
  ApiRepository(this.dio);
  final Dio dio;
  Future<List<Map<String, dynamic>>> list(String path, {Map<String, dynamic>? query}) async =>
    recordsFrom((await dio.get(path, queryParameters: query)).data);
  Future<Map<String, dynamic>> get(String path) async =>
    Map<String, dynamic>.from((await dio.get(path)).data as Map);
  Future<Response<dynamic>> post(String path, {Object? data, Options? options}) => dio.post(path, data: data, options: options);
}
