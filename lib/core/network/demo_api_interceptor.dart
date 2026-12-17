import 'package:dio/dio.dart';

/// Deterministic local API substitute for development, demos and UI testing.
/// No network request is made while demo mode is enabled.
class DemoApiInterceptor extends Interceptor {
  String? _checkInAt;
  String? _checkOutAt;
  final List<Map<String,dynamic>> _attendanceEvents=[];

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final path = options.path;
    final method = options.method.toUpperCase();
    dynamic data;

    if (path.endsWith('/identity/login') && method == 'POST') {
      data = {
        'accessToken': 'demo-access-token',
        'refreshToken': 'demo-refresh-token',
        'accessTokenExpiresAt': DateTime.now().add(const Duration(minutes: 15)).toIso8601String(),
        'refreshTokenExpiresAt': DateTime.now().add(const Duration(days: 30)).toIso8601String(),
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
    } else if (path.endsWith('/identity/refresh') && method == 'POST') {
      data = {'accessToken':'demo-access-token-${DateTime.now().millisecondsSinceEpoch}','refreshToken':'demo-refresh-token-${DateTime.now().millisecondsSinceEpoch}'};
    } else if (path.endsWith('/identity/me')) {
      data = {
        'id': 'demo-employee-001',
        'displayName': 'Alex Morgan',
        'name': 'Alex Morgan',
        'email': 'alex.morgan@example.test',
        'role': 'Field Employee',
        'employeeCode': 'AG-1001',
        'branchName': 'Central Operations',
        'branchId': 'demo-branch-001',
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
      data = List<Map<String,dynamic>>.from(_attendanceEvents);
    } else if ((path.endsWith('/attendance/events') || path.endsWith('/attendance/qr-redeem')) && method == 'POST') {
      final body=Map<String,dynamic>.from(options.data as Map? ?? {});
      final eventType=path.endsWith('/qr-redeem')?'CheckIn':(body['eventType']?.toString()??'CheckIn');
      final occurredAt=body['occurredAt']?.toString()??DateTime.now().toUtc().toIso8601String();
      _attendanceEvents.add({'id':'demo-att-${_attendanceEvents.length+1}','eventType':eventType,'occurredAt':occurredAt,'status':'Accepted','source':body['source']??'Qr'});
      if(eventType=='CheckIn')_checkInAt=occurredAt;if(eventType=='CheckOut')_checkOutAt=occurredAt;
      data={'success':true,'status':'Accepted','eventType':eventType,'source':'local-demo'};
    } else if (path.endsWith('/schedules/me')) {
      data={'schedules':[{'dayOfWeek':'Monday','startTime':'09:00','endTime':'18:00','timeZoneId':'Asia/Kolkata'}],'exceptions':[]};
    } else if (path.endsWith('/privacy/me')) {
      data={'locationForAttendance':true,'locationForVisits':true,'pushNotifications':true,'productUpdates':false};
    } else if (path.endsWith('/payroll/me/') || path.endsWith('/payroll/me')) {
      data={'items':[{'id':'demo-pay-001','year':2026,'month':11,'grossAmount':50000,'deductionAmount':8000,'netAmount':42000,'currency':'INR','reference':'DEMO-PAY-001'}]};
    } else if (path.endsWith('/hr/office-location/employee')) {
      data = {'officeName': 'Central Operations', 'name': 'Central Operations'};
    } else if (path.contains('/payroll/me/') && path.endsWith('/pdf') && method == 'GET') {
      data=List<int>.from('%PDF-1.4\n% Demo payslip\n%%EOF'.codeUnits);
    } else if (path.startsWith('/documents/') && !path.endsWith('/documents/me') && method == 'GET') {
      data=List<int>.from('%PDF-1.4\n% Demo employee document\n%%EOF'.codeUnits);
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
    if (path.contains('visit-evidence')) return [{'id':'DEMO-EVIDENCE-01','title':'Site photograph','description':'Demo visit evidence','status':'Submitted'}];
    if (path.contains('customer-verifications')) return [{'id':'DEMO-VERIFY-01','title':'Customer email verification','status':'Acknowledged'}];
    if (path.contains('crm/leads')) return [{'id':'DEMO-LEAD-01','companyName':'Northwind Traders','contactName':'Alex Smith','email':'alex@example.test','status':'New'}];
    if (path.contains('request')) return [{'id':'DEMO-REQ-01','category':'General','description':'Sample employee request','status':'Submitted'}];
    if (path.contains('territory')) return [{'id':'DEMO-TERR-01','title':'Central territory','description':'Demo territory assignment','status':'Assigned'}];
    if (path.contains('campaign')) return [{'id':'DEMO-CAMP-01','title':'Customer outreach','description':'Demo campaign','status':'Assigned'}];
    if (path.contains('onboarding')) return [{'id':'DEMO-ONB-01','title':'Review employee handbook','description':'Complete joining checklist','status':'Submitted'}];
    if (path.contains('activity')) return [{'id':'DEMO-ACT-01','title':'Visit started','description':'Location captured during demo','status':'Recorded'}];
    if (path.contains('reimbursement-notes')) return [{'id':'DEMO-REC-01','title':'Taxi receipt','description':'Demo receipt attachment','status':'Submitted'}];
    if (path.contains('visit')) {
      return [
        {'id': 'VIS-001', 'title': 'Northwind Traders', 'customerName': 'Northwind Traders', 'status': 'Planned', 'state':'Planned', 'location': 'Kozhikode', 'plannedAt': 'Today, 10:30 AM'},
        {'id': 'VIS-002', 'title': 'Bluewave Systems', 'customerName': 'Bluewave Systems', 'status': 'Started', 'state':'Started', 'location': 'Kozhikode', 'plannedAt': 'Today, 2:00 PM'},
      ];
    }
    if (path.contains('task')) {
      return [
        {'id': 'TSK-001', 'title': 'Complete site verification', 'description': 'Verify customer premises and capture notes.', 'status': 'InProgress', 'priority': 'High'},
        {'id': 'TSK-002', 'title': 'Submit daily report', 'description': 'Review and submit today’s field report.', 'status': 'Assigned', 'priority': 'Normal'},
      ];
    }
    if (path.contains('notification')) {
      return [
        {'id': 'NTF-001', 'title': 'Schedule updated', 'description': 'Your field schedule is ready.', 'status':'Submitted','createdAt': 'Today'},
        {'id': 'NTF-002', 'title': 'Policy reminder', 'description': 'Remember to check in at your assigned location.', 'status':'Acknowledged','createdAt': 'Yesterday'},
      ];
    }
    if (path.contains('leave')) {
      return [{'id': 'LEV-001', 'type': 'Casual leave', 'status': 'Approved', 'fromDate': '2026-12-20', 'toDate': '2026-12-21'}];
    }
    if (path.contains('expense')) {
      return [{'id': 'EXP-001', 'title': 'Local travel', 'amount': 240, 'currency': 'INR', 'status': 'Pending'}];
    }
    if (path.contains('payslip') || path.contains('payroll')) {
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
