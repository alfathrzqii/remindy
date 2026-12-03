/// Zero-dependency, zero-regex date & time formatter for Remindy.
///
/// Replaces `intl`'s `DateFormat` (eliminating per-frame pattern parsing
/// allocations and direct `intl` usage) with crisp Indonesian short labels.
abstract final class DateFormatter {
  static const List<String> _weekdays = <String>[
    'Sen',
    'Sel',
    'Rab',
    'Kam',
    'Jum',
    'Sab',
    'Min',
  ];

  static const List<String> _months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static String _twoDigits(int value) => value < 10 ? '0$value' : '$value';

  /// Formats `HH:mm` in 24-hour format with leading zeros.
  static String formatTime(int hour, int minute) {
    return '${_twoDigits(hour)}:${_twoDigits(minute)}';
  }

  /// Formats date as e.g. `Min, 23 Nov 2026`.
  static String formatDateFull(DateTime date) {
    final dayName = _weekdays[date.weekday - 1];
    final monthName = _months[date.month - 1];
    return '$dayName, ${date.day} $monthName ${date.year}';
  }

  /// Formats date compactly as e.g. `Hari ini`, `Besok`, or `Min, 23 Nov`.
  static String formatDateRelative(DateTime date, {DateTime? now}) {
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    final target = DateTime(date.year, date.month, date.day);
    final diffDays = target.difference(today).inDays;

    if (diffDays == 0) return 'Hari ini';
    if (diffDays == 1) return 'Besok';
    if (diffDays == -1) return 'Kemarin';

    final dayName = _weekdays[date.weekday - 1];
    final monthName = _months[date.month - 1];
    if (date.year != reference.year) {
      return '$dayName, ${date.day} $monthName ${date.year}';
    }
    return '$dayName, ${date.day} $monthName';
  }

  /// Formats task deadline as e.g. `Hari ini • 23:59` or `Min, 23 Nov • 07:00`.
  static String formatTaskDeadline(DateTime deadline, {DateTime? now}) {
    final datePart = formatDateRelative(deadline, now: now);
    final timePart = formatTime(deadline.hour, deadline.minute);
    return '$datePart • $timePart';
  }

  /// Returns true if [a] and [b] fall on the same calendar date.
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
