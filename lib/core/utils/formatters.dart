import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

class Formatters {
  // Currency formatter
  static String currency(double amount) {
    return '${AppConstants.currency}${amount.toStringAsFixed(2)}';
  }

  // Date formatter
  static String date(DateTime dateTime) {
    return DateFormat(AppConstants.dateFormat).format(dateTime);
  }

  // Time formatter
  static String time(DateTime dateTime) {
    return DateFormat(AppConstants.timeFormat).format(dateTime);
  }

  // DateTime formatter
  static String dateTime(DateTime dateTime) {
    return DateFormat(AppConstants.dateTimeFormat).format(dateTime);
  }

  // Percentage formatter
  static String percentage(double value) {
    return '${value.toStringAsFixed(1)}%';
  }

  // Number formatter with commas
  static String number(double value) {
    final formatter = NumberFormat('#,##,##0.00', 'en_IN');
    return formatter.format(value);
  }

  // Phone number formatter
  static String phone(String phone) {
    if (phone.length == 10) {
      return '+91 ${phone.substring(0, 5)} ${phone.substring(5)}';
    }
    return phone;
  }
}
