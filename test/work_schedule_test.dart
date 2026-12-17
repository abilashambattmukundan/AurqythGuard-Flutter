import 'package:flutter_test/flutter_test.dart';
import 'package:aurqythguard/features/workmode/work_schedule.dart';

void main() {
  group('WorkSchedule.isWithinWindow', () {
    test('allows time inside a normal shift', () {
      expect(WorkSchedule.isWithinWindow(now: DateTime(2026, 12, 17, 10), start: '09:00', end: '18:00'), isTrue);
    });
    test('blocks time outside a normal shift', () {
      expect(WorkSchedule.isWithinWindow(now: DateTime(2026, 12, 17, 20), start: '09:00', end: '18:00'), isFalse);
    });
    test('supports overnight shifts', () {
      expect(WorkSchedule.isWithinWindow(now: DateTime(2026, 12, 17, 1), start: '22:00', end: '06:00'), isTrue);
    });
    test('fails closed when start and end are identical', () {
      expect(WorkSchedule.isWithinWindow(now: DateTime(2026, 12, 17, 10), start: '09:00', end: '09:00'), isFalse);
    });
    test('rejects invalid policy time values', () {
      expect(WorkSchedule.isWithinWindow(now: DateTime(2026, 12, 17, 10), start: '9am', end: '18:00'), isFalse);
    });
  });
}
