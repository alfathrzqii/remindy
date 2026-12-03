import 'package:flutter_test/flutter_test.dart';
import 'package:remindy/core/utils/date_formatter.dart';

void main() {
  group('DateFormatter', () {
    final now = DateTime(2026, 11, 25, 10, 0);

    test('formats time with zero padding', () {
      expect(DateFormatter.formatTime(7, 5), '07:05');
      expect(DateFormatter.formatTime(23, 59), '23:59');
      expect(DateFormatter.formatTime(0, 0), '00:00');
    });

    test('formats full Indonesian date cleanly', () {
      // 2026-11-25 is Wednesday (Rab)
      expect(DateFormatter.formatDateFull(now), 'Rab, 25 Nov 2026');
    });

    test('formats relative task deadlines for today, tomorrow, yesterday, other', () {
      expect(
        DateFormatter.formatTaskDeadline(DateTime(2026, 11, 25, 21, 30), now: now),
        'Hari ini • 21:30',
      );
      expect(
        DateFormatter.formatTaskDeadline(DateTime(2026, 11, 26, 8, 0), now: now),
        'Besok • 08:00',
      );
      expect(
        DateFormatter.formatTaskDeadline(DateTime(2026, 11, 24, 15, 45), now: now),
        'Kemarin • 15:45',
      );
      expect(
        DateFormatter.formatTaskDeadline(DateTime(2026, 11, 29, 23, 59), now: now),
        'Min, 29 Nov • 23:59',
      );
      expect(
        DateFormatter.formatTaskDeadline(DateTime(2027, 1, 5, 9, 0), now: now),
        'Sel, 5 Jan 2027 • 09:00',
      );
    });

    test('isSameDay detects calendar equality across hours', () {
      expect(
        DateFormatter.isSameDay(
          DateTime(2026, 11, 25, 0, 1),
          DateTime(2026, 11, 25, 23, 59),
        ),
        isTrue,
      );
      expect(
        DateFormatter.isSameDay(
          DateTime(2026, 11, 25, 23, 59),
          DateTime(2026, 11, 26, 0, 0),
        ),
        isFalse,
      );
    });
  });
}
