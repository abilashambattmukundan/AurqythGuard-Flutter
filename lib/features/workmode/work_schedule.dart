class WorkSchedule {
  WorkSchedule._();

  static bool isWithinWindow({
    required DateTime now,
    required String start,
    required String end,
  }) {
    final pattern = RegExp(r'^([01]\d|2[0-3]):([0-5]\d));
    final startMatch = pattern.firstMatch(start);
    final endMatch = pattern.firstMatch(end);
    if (startMatch == null || endMatch == null) return false;
    final from = int.parse(startMatch[1]!) * 60 + int.parse(startMatch[2]!);
    final to = int.parse(endMatch[1]!) * 60 + int.parse(endMatch[2]!);
    final current = now.hour * 60 + now.minute;
    if (from == to) return true;
    return from < to
        ? current >= from && current <= to
        : current >= from || current <= to;
  }
}
);
    final startMatch = pattern.firstMatch(start);
    final endMatch = pattern.firstMatch(end);
    if (startMatch == null || endMatch == null) return false;
    final from = int.parse(startMatch[1]!) * 60 + int.parse(startMatch[2]!);
    final to = int.parse(endMatch[1]!) * 60 + int.parse(endMatch[2]!);
    final current = now.hour * 60 + now.minute;
    if (from == to) return true;
    return from < to
        ? current >= from && current <= to
        : current >= from || current <= to;
  }
}
