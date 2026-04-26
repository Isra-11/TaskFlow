import 'package:intl/intl.dart';

class DateFormatter {
  DateFormatter._();

  static String format(DateTime date, {String pattern = 'dd/MM/yyyy'}) {
    return DateFormat(pattern).format(date);
  }

  static String formatWithTime(DateTime date) {
    return DateFormat('dd/MM/yyyy HH:mm').format(date);
  }

  static String relative(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      if (diff.inHours == 0) {
        if (diff.inMinutes < 2) return "À l'instant";
        return 'Il y a ${diff.inMinutes} minutes';
      }
      return 'Il y a ${diff.inHours}h';
    }
    if (diff.inDays == 1) return 'Hier';
    if (diff.inDays < 7) return 'Il y a ${diff.inDays} jours';
    return format(date);
  }

  static bool isOverdue(DateTime? dueDate) {
    if (dueDate == null) return false;
    return dueDate.isBefore(DateTime.now());
  }

  static bool isDueSoon(DateTime? dueDate, {int days = 2}) {
    if (dueDate == null) return false;
    final now = DateTime.now();
    return dueDate.isAfter(now) &&
        dueDate.isBefore(now.add(Duration(days: days)));
  }

  static String dueDateLabel(DateTime? dueDate) {
    if (dueDate == null) return 'Pas de date limite';
    if (isOverdue(dueDate)) return 'En retard - ${format(dueDate)}';
    if (isDueSoon(dueDate)) return 'Bientôt - ${format(dueDate)}';
    return format(dueDate);
  }
}