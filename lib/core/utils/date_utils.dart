import 'package:intl/intl.dart';

class AppDateUtils {
  static final DateFormat dateFormat = DateFormat('MMM dd, yyyy');
  static final DateFormat dateTimeFormat = DateFormat('MMM dd, yyyy HH:mm');
  
  static String formatDate(DateTime date) {
    return dateFormat.format(date);
  }
  
  static String formatDateTime(DateTime date) {
    return dateTimeFormat.format(date);
  }
  
  static bool isOverdue(DateTime? dueDate) {
    if (dueDate == null) return false;
    return dueDate.isBefore(DateTime.now());
  }
}