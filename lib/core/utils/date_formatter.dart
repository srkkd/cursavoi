import 'package:flutter/cupertino.dart';
import 'package:intl/intl.dart';
import '../localization/app_localizations.dart';

class DateFormatter {
  static String format(BuildContext context, DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final checkDate = DateTime(date.year, date.month, date.day);

    if (checkDate == today) {
      return DateFormat('HH:mm').format(date);
    } else if (checkDate == yesterday) {
      return 'yesterday'.tr(context);
    } else {
      return DateFormat('dd.MM.yy').format(date);
    }
  }
}
