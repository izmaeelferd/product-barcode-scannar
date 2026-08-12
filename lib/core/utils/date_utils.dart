import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static String friendlyDateTime(DateTime dt) =>
      DateFormat('dd MMM yyyy • hh:mm a').format(dt);

  static String friendlyDate(DateTime dt) =>
      DateFormat('dd MMM yyyy').format(dt);

  static String exportDate(DateTime dt) => DateFormat('dd-MM-yyyy').format(dt);

  static String exportTime(DateTime dt) => DateFormat('HH:mm').format(dt);

  static String fileDate(DateTime dt) => DateFormat('yyyy-MM-dd').format(dt);

  static String defaultSessionName(DateTime dt) =>
      'Scan - ${DateFormat('dd MMM yyyy').format(dt)}';

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
