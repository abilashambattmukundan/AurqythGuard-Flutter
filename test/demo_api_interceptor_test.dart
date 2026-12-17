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
        'tenantCode': 'DEMO',
        'email': 'employee@example.test',
        'password': 'demo-password',
      });
      final session = response.data['session'] as Map;
      expect(session['accessToken'], 'demo-access-token');
      expect(session['refreshToken'], 'demo-refresh-token');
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

    test('records check-in locally and reflects it in attendance status', () async {
      final response = await dio.post('/attendance/check-in', data: {'latitude': 0.0});
      final attendance = await dio.get('/attendance/me');
      expect(response.data['success'], isTrue);
      expect(attendance.data['status'], 'Checked in');
      expect(attendance.data['checkInAt'], isNotNull);
    });

    test('records check-out locally after check-in', () async {
      await dio.post('/attendance/check-in');
      await dio.post('/attendance/check-out');
      final attendance = await dio.get('/attendance/me');
      expect(attendance.data['status'], 'Checked out');
      expect(attendance.data['checkOutAt'], isNotNull);
    });
  });
}
