import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static String fullDate(DateTime date) {
    return DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(date);
  }

  static String mediumDate(DateTime date) {
    return DateFormat('d MMM yyyy', 'id_ID').format(date);
  }

  static String shortDayMonth(DateTime date) {
    return DateFormat('d MMM', 'id_ID').format(date);
  }

  static String dateTimeWib(DateTime date) {
    return '${DateFormat('d MMM yyyy HH.mm', 'id_ID').format(date)} WIB';
  }

  static String timeOnly(DateTime date) {
    return DateFormat('HH.mm', 'id_ID').format(date);
  }

  static String monthYear(DateTime date) {
    return DateFormat('MMMM yyyy', 'id_ID').format(date);
  }
}