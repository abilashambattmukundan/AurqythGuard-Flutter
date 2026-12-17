import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aurqythguard/core/network/demo_api_interceptor.dart';

void main() {
  late Dio dio;

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'https://demo.invalid/api/v1'));
    dio.interceptors.add(DemoApiInterceptor());
  });

  tearDown(() => dio.close(force: true));

  group('DemoApiInterceptor', () {
    test('provides a local employee session without a network request', () async {
      final response = await dio.post('/identity/login', data: {
        'email': 'employee@example.test',
        'password': 'demo-password',
      });
      final session = response.data['session'] as Map;
      expect(session['accessToken'], 'demo-access-token');
      expect((session['user'] as Map)['id'], 'demo-employee-001');
      expect(response.headers.value('x-aurqythguard-mode'), 'demo');
    });

    test('provides work schedule policy locally', () async {
      final response = await dio.get('/work-mode/policy');
      expect(response.data['startTime'], '00:00');
      expect(response.data['endTime'], '23:59');
      expect(response.data['requireQrForAttendance'], isFalse);
    });

    test('provides attendance and office details locally', () async {
      final attendance = await dio.get('/attendance/me');
      final office = await dio.get('/hr/office-location/employee');
      expect(attendance.data['source'], 'local-demo');
      expect(office.data['officeName'], 'Central Operations');
    });

    test('returns sample visits and tasks', () async {
      final visits = await dio.get('/visits');
      final tasks = await dio.get('/tasks');
      expect((visits.data['items'] as List), isNotEmpty);
      expect((tasks.data['items'] as List), isNotEmpty);
    });

    test('accepts local write actions without contacting a server', () async {
      final response = await dio.post('/attendance/check-in', data: {'latitude': 11.2});
      expect(response.data['success'], isTrue);
      expect(response.data['source'], 'local-demo');
    });
  });
}
