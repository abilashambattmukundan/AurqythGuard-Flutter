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
      expect(response.data['accessToken'], 'demo-access-token');
      expect(response.data['refreshToken'], 'demo-refresh-token');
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
      expect(attendance.data, isA<List>());
      expect(office.data['officeName'], 'Central Operations');
    });

    test('returns sample visits and tasks', () async {
      final visits = await dio.get('/visits/me');
      final tasks = await dio.get('/tasks/me');
      expect((visits.data['items'] as List), isNotEmpty);
      expect((tasks.data['items'] as List), isNotEmpty);
    });

    test('records check-in locally using the backend event contract', () async {
      final response = await dio.post('/attendance/events', data: {
        'eventType':'CheckIn','source':'Gps','idempotencyKey':'demo-check-in-1',
        'occurredAt':DateTime.now().toUtc().toIso8601String(),
      });
      final attendance = await dio.get('/attendance/me');
      expect(response.data['success'], isTrue);
      expect(attendance.data, hasLength(1));
      expect(attendance.data.first['eventType'], 'CheckIn');
    });

    test('records check-out locally after check-in', () async {
      await dio.post('/attendance/events', data: {
        'eventType':'CheckIn','source':'Gps','idempotencyKey':'demo-check-in-2',
        'occurredAt':DateTime.now().toUtc().toIso8601String(),
      });
      await dio.post('/attendance/events', data: {
        'eventType':'CheckOut','source':'Gps','idempotencyKey':'demo-check-out-2',
        'occurredAt':DateTime.now().add(const Duration(minutes:30)).toUtc().toIso8601String(),
      });
      final attendance = await dio.get('/attendance/me');
      expect(attendance, isA<Response>());
      expect(attendance.data.last['eventType'], 'CheckOut');
    });
  });
}
