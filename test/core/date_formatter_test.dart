import 'package:flutter_test/flutter_test.dart';
import 'package:todo/core/utils/date_formatter.dart';

void main() {
  test('formatDueDate returns a readable short date', () {
    expect(DateFormatter.formatDueDate(DateTime(2026, 1, 15)), 'Jan 15, 2026');
  });

  test('formatDateTime includes date and 12-hour time', () {
    expect(
      DateFormatter.formatDateTime(DateTime(2026, 1, 15, 14, 30)),
      'Jan 15, 2026 • 2:30 PM',
    );
  });
}
