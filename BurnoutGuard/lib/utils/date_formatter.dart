// lib/utils/date_formatter.dart
import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static String listTile(DateTime dt) =>
      DateFormat('EEE, MMM d · h:mm a').format(dt);

  static String shortDate(DateTime dt) =>
      DateFormat('MMM d').format(dt);

  static String fullDate(DateTime dt) =>
      DateFormat('MMMM d, yyyy').format(dt);

  static String time(DateTime dt) =>
      DateFormat('h:mm a').format(dt);

  static String chartLabel(DateTime dt) =>
      DateFormat('M/d').format(dt);

  static String greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }
}
