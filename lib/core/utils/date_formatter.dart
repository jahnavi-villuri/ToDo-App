import 'package:intl/intl.dart';

/// Formats [DateTime] values consistently across the UI.
abstract final class DateFormatter {
  static final DateFormat _shortDate = DateFormat('MMM d, y');
  static final DateFormat _dateTime = DateFormat('MMM d, y • h:mm a');

  static String formatDueDate(DateTime date) => _shortDate.format(date);

  static String formatDateTime(DateTime date) => _dateTime.format(date);
}
