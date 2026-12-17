import 'package:dio/dio.dart';

/// Deterministic local API substitute for development, demos and UI testing.
/// No network request is made while demo mode is enabled.
class DemoApiInterceptor extends Interceptor {
  String? _checkInAt;
  String? _checkOutAt;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final path = options.path;
    final method = options.method.toUpperCase();
    dynamic data;

    if (path.endsWith('/identity/login') && method == 'POST') {
      data = {
        'requiresMfa': false,
        'session': {
          'accessToken': 'demo-access-token',
          'refreshToken': 'demo-refresh-token',
          'tokenType': 'Bearer',
          'expiresIn': 3600,
          'user': {
            'id': 'demo-employee-001',
            'displayName': 'Alex Morgan',
            'email': 'alex.morgan@example.test',
            'role': 'Field Employee',
            'employeeCode': 'AG-1001',
            'branchName': 'Central Operations',
          },
        },
      };
    } else if (path.endsWith('/identity/mfa/verify') && method == 'POST') {
      data = {
        'session': {
          'accessToken': 'demo-access-token',
          'tokenType': 'Bearer',
          'user': {'id': 'demo-employee-001', 'displayName': 'Alex Morgan'},
        },
      };
    } else if (path.endsWith('/identity/me/navigation')) {
      data = {
        'items': [
          {'id': 'overview'}, {'id': 'attendance'}, {'id': 'customers-visits'},
          {'id': 'tasks'}, {'id': 'expenses'}, {'id': 'privacy'},
          {'id': 'leave'}, {'id': 'daily-reports'}, {'id': 'notifications'},
          {'id': 'my-requests'}, {'id': 'my-payslips'}, {'id': 'my-documents'},
          {'id': 'tickets'}, {'id': 'routes'}, {'id': 'activity'},
          {'id': 'employee-onboarding'}, {'id': 'schedules'},
        ],
      };
    } else if (path.endsWith('/identity/me')) {
      data = {
        'id': 'demo-employee-001',
        'displayName': 'Alex Morgan',
        'name': 'Alex Morgan',
        'email': 'alex.morgan@example.test',
        'role': 'Field Employee',
        'employeeCode': 'AG-1001',
        'branchName': 'Central Operations',
        'companyName': 'AurqythGuard Demo Organisation',
        'source': 'local-demo',
      };
    } else if (path.endsWith('/work-mode/policy')) {
      data = {
        'enabled': true,
        'workModeEnabled': true,
        'enforceWorkWindow': true,
        'startTime': '00:00',
        'endTime': '23:59',
        'requireQrForAttendance': false,
        'allowSelfServiceOutsideWorkWindow': false,
        'source': 'local-demo-policy',
      };
    } else if (path.endsWith('/attendance/me')) {
      data = {
        'status': _checkOutAt != null
            ? 'Checked out'
            : (_checkInAt != null ? 'Checked in' : 'Not checked in'),
        'checkInAt': _checkInAt,
        'checkOutAt': _checkOutAt,
        'source': 'local-demo',
      };
    } else if (path.endsWith('/attendance/check-in') && method == 'POST') {
      _checkInAt = DateTime.now().toIso8601String();
      data = {'success': true, 'status': 'checked-in', 'source': 'local-demo'};
    } else if (path.endsWith('/attendance/check-out') && method == 'POST') {
      _checkOutAt = DateTime.now().toIso8601String();
      data = {'success': true, 'status': 'checked-out', 'source': 'local-demo'};
    } else if (path.endsWith('/hr/office-location/employee')) {
      data = {'officeName': 'Central Operations', 'name': 'Central Operations'};
    } else if (method == 'GET') {
      data = {'items': _itemsFor(path), 'source': 'local-demo'};
    } else {
      data = {
        'success': true,
        'id': 'demo-${DateTime.now().microsecondsSinceEpoch}',
        'status': 'accepted',
        'source': 'local-demo',
        'message': 'Action recorded in the local demonstration session.',
      };
    }

    handler.resolve(Response<dynamic>(
      requestOptions: options,
      statusCode: 200,
      data: data,
      headers: Headers.fromMap({'x-aurqythguard-mode': ['demo']}),
    ));
  }

  List<Map<String, dynamic>> _itemsFor(String path) {
    if (path.contains('visit')) {
      return [
        {'id': 'VIS-001', 'title': 'Northwind Traders', 'customerName': 'Northwind Traders', 'status': 'Scheduled', 'location': 'Kozhikode', 'scheduledAt': 'Today, 10:30 AM'},
        {'id': 'VIS-002', 'title': 'Bluewave Systems', 'customerName': 'Bluewave Systems', 'status': 'In progress', 'location': 'Kozhikode', 'scheduledAt': 'Today, 2:00 PM'},
      ];
    }
    if (path.contains('task')) {
      return [
        {'id': 'TSK-001', 'title': 'Complete site verification', 'description': 'Verify customer premises and capture notes.', 'status': 'In progress', 'priority': 'High'},
        {'id': 'TSK-002', 'title': 'Submit daily report', 'description': 'Review and submit today’s field report.', 'status': 'Pending', 'priority': 'Normal'},
      ];
    }
    if (path.contains('notification')) {
      return [
        {'id': 'NTF-001', 'title': 'Schedule updated', 'message': 'Your field schedule is ready.', 'createdAt': 'Today'},
        {'id': 'NTF-002', 'title': 'Policy reminder', 'message': 'Remember to check in at your assigned location.', 'createdAt': 'Yesterday'},
      ];
    }
    if (path.contains('leave')) {
      return [{'id': 'LEV-001', 'type': 'Casual leave', 'status': 'Approved', 'fromDate': '2026-12-20', 'toDate': '2026-12-21'}];
    }
    if (path.contains('expense')) {
      return [{'id': 'EXP-001', 'title': 'Local travel', 'amount': 240, 'currency': 'INR', 'status': 'Pending'}];
    }
    if (path.contains('payslip')) {
      return [{'id': 'PAY-001', 'period': 'November 2026', 'netPay': 42000, 'currency': 'INR', 'status': 'Available'}];
    }
    if (path.contains('document')) {
      return [{'id': 'DOC-001', 'title': 'Employee handbook', 'category': 'Policy', 'status': 'Available'}];
    }
    if (path.contains('support') || path.contains('ticket')) {
      return [{'id': 'TKT-001', 'title': 'Device setup assistance', 'status': 'Open', 'priority': 'Normal'}];
    }
    if (path.contains('report')) {
      return [{'id': 'RPT-001', 'title': 'Daily field summary', 'date': 'Today', 'status': 'Draft'}];
    }
    if (path.contains('schedule') || path.contains('route')) {
      return [{'id': 'SCH-001', 'title': 'Field operations', 'startTime': '09:00', 'endTime': '18:00', 'status': 'Scheduled'}];
    }
    return [];
  }
}
