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
    test('allows the exact start minute', () {
      expect(WorkSchedule.isWithinWindow(now: DateTime(2026, 12, 17, 9), start: '09:00', end: '18:00'), isTrue);
    });
    test('allows the exact end minute', () {
      expect(WorkSchedule.isWithinWindow(now: DateTime(2026, 12, 17, 18), start: '09:00', end: '18:00'), isTrue);
    });
    test('blocks one minute after a normal shift ends', () {
      expect(WorkSchedule.isWithinWindow(now: DateTime(2026, 12, 17, 18, 1), start: '09:00', end: '18:00'), isFalse);
    });
    test('handles midnight-crossing shifts before midnight', () {
      expect(WorkSchedule.isWithinWindow(now: DateTime(2026, 12, 17, 23, 59), start: '22:00', end: '06:00'), isTrue);
    });
    test('handles midnight-crossing shifts after midnight', () {
      expect(WorkSchedule.isWithinWindow(now: DateTime(2026, 12, 17, 0), start: '22:00', end: '06:00'), isTrue);
    });
    test('blocks time in the daytime gap of an overnight shift', () {
      expect(WorkSchedule.isWithinWindow(now: DateTime(2026, 12, 17, 12), start: '22:00', end: '06:00'), isFalse);
    });
    test('fails closed when start and end are identical', () {
      expect(WorkSchedule.isWithinWindow(now: DateTime(2026, 12, 17, 10), start: '09:00', end: '09:00'), isFalse);
    });
    test('rejects malformed policy time values', () {
      expect(WorkSchedule.isWithinWindow(now: DateTime(2026, 12, 17, 10), start: '9am', end: '18:00'), isFalse);
    });
    test('rejects out-of-range hour values', () {
      expect(WorkSchedule.isWithinWindow(now: DateTime(2026, 12, 17, 10), start: '24:00', end: '18:00'), isFalse);
    });
    test('rejects out-of-range minute values', () {
      expect(WorkSchedule.isWithinWindow(now: DateTime(2026, 12, 17, 10), start: '09:60', end: '18:00'), isFalse);
    });
  });
}
