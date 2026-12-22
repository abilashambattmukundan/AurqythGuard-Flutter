import 'package:flutter_test/flutter_test.dart';
import 'package:aurqythguard/core/network/manager_route_access.dart';

void main() {
  group('manager route access', () {
    test('denies manager routes when the profile has no permissions', () {
      expect(hasManagerRouteAccess('/manager-dashboard', const {}), isFalse);
      expect(hasManagerRouteAccess('/manager-approvals', const {}), isFalse);
    });

    test('allows a route when the server profile grants a matching permission', () {
      expect(hasManagerRouteAccess('/manager-schedules', {'schedule.manage'}), isTrue);
      expect(hasManagerRouteAccess('/manager-approvals', {'leave.review'}), isTrue);
    });

    test('does not treat unrelated permissions as manager access', () {
      expect(hasManagerRouteAccess('/manager-workforce', {'attendance.record'}), isFalse);
    });

    test('does not restrict non-manager routes', () {
      expect(hasManagerRouteAccess('/attendance', const {}), isTrue);
    });

    test('parses only non-empty string permission codes', () {
      expect(parsePermissionCodes({
        'permissions': ['schedule.manage', '', null, 7, ' leave.review '],
      }), {'schedule.manage', 'leave.review'});
    });

    test('fails closed for absent or malformed permission lists', () {
      expect(parsePermissionCodes(null), isEmpty);
      expect(parsePermissionCodes({'permissions': 'schedule.manage'}), isEmpty);
    });
  });
}
