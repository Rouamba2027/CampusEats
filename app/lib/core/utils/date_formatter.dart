import 'package:intl/intl.dart';

class DateFormatter {
  static String dayMonth(DateTime date) {
    return DateFormat('dd MMM', 'fr_FR').format(date);
  }

  static String fullDate(DateTime date) {
    return DateFormat('dd MMMM yyyy', 'fr_FR').format(date);
  }

  static String time(DateTime date) {
    return DateFormat('HH:mm', 'fr_FR').format(date);
  }

  static String dayMonthTime(DateTime date) {
    return DateFormat('dd MMM, HH:mm', 'fr_FR').format(date);
  }

  static String weekday(DateTime date) {
    return DateFormat('EEEE', 'fr_FR').format(date);
  }
}
