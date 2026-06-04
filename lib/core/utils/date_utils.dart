import 'package:intl/intl.dart';

/// Utility class for date formatting and comparison.
class AppDateUtils {
  AppDateUtils._();

  static final DateFormat _dateFormat = DateFormat('MMM d, yyyy');
  static final DateFormat _shortDateFormat = DateFormat('MMM d');
  static final DateFormat _timeFormat = DateFormat('h:mm a');
  static final DateFormat _firestoreFormat = DateFormat('yyyy-MM-dd');

  /// Format a date to a readable string (e.g., "May 1, 2025")
  static String formatDate(DateTime date) {
    return _dateFormat.format(date);
  }

  /// Format a date to a short string (e.g., "May 1")
  static String formatShortDate(DateTime date) {
    return _shortDateFormat.format(date);
  }

  /// Format time (e.g., "2:30 PM")
  static String formatTime(DateTime date) {
    return _timeFormat.format(date);
  }

  /// Returns a human-friendly due date label.
  static String formatDueDate(DateTime? date) {
    if (date == null) return 'No due date';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final yesterday = today.subtract(const Duration(days: 1));
    final dueDay = DateTime(date.year, date.month, date.day);

    if (dueDay == today) return 'Today';
    if (dueDay == tomorrow) return 'Tomorrow';
    if (dueDay == yesterday) return 'Yesterday';

    return _dateFormat.format(date);
  }

  /// Check if a date is overdue (before today)
  static bool isOverdue(DateTime? date) {
    if (date == null) return false;
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day);
    final dueDay = DateTime(date.year, date.month, date.day);
    return dueDay.isBefore(todayStart);
  }

  /// Check if a date is today
  static bool isToday(DateTime? date) {
    if (date == null) return false;
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  /// Check if a date is tomorrow
  static bool isTomorrow(DateTime? date) {
    if (date == null) return false;
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return date.year == tomorrow.year &&
        date.month == tomorrow.month &&
        date.day == tomorrow.day;
  }

  /// Get the start of today
  static DateTime get startOfToday {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  /// Format to Firestore-compatible string
  static String toFirestoreString(DateTime date) {
    return _firestoreFormat.format(date);
  }
}
