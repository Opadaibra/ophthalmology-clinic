import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static final DateFormat _dateFormat = DateFormat('dd/MM/yyyy');
  static final DateFormat _timeFormat = DateFormat('HH:mm');
  static final DateFormat _dateTimeFormat = DateFormat('dd/MM/yyyy HH:mm');
  static final DateFormat _isoFormat = DateFormat('yyyy-MM-dd');
  static final DateFormat _arabicDayFormat = DateFormat('EEEE', 'ar');
  static final DateFormat _arabicFullFormat = DateFormat('d MMMM yyyy', 'ar');

  /// تنسيق التاريخ بالصيغة العربية dd/MM/yyyy
  static String formatDate(DateTime? date) {
    if (date == null) return '-';
    return _dateFormat.format(date);
  }

  /// تنسيق الوقت HH:mm
  static String formatTime(DateTime? date) {
    if (date == null) return '-';
    return _timeFormat.format(date);
  }

  /// تنسيق التاريخ والوقت
  static String formatDateTime(DateTime? date) {
    if (date == null) return '-';
    return _dateTimeFormat.format(date);
  }

  /// تنسيق التاريخ بالصيغة العربية الكاملة
  static String formatArabicDate(DateTime? date) {
    if (date == null) return '-';
    try {
      final day = _arabicDayFormat.format(date);
      final fullDate = _arabicFullFormat.format(date);
      return '$day، $fullDate';
    } catch (_) {
      return _dateFormat.format(date);
    }
  }

  /// تحويل نص ISO إلى DateTime
  static DateTime? parseIso(String? isoString) {
    if (isoString == null || isoString.isEmpty) return null;
    try {
      return DateTime.parse(isoString);
    } catch (_) {
      return null;
    }
  }

  /// تحويل نص dd/MM/yyyy إلى DateTime
  static DateTime? parseDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return null;
    try {
      return _dateFormat.parse(dateString);
    } catch (_) {
      return null;
    }
  }

  /// الحصول على التاريخ الحالي كـ ISO String
  static String nowIso() => DateTime.now().toIso8601String();

  /// الحصول على التاريخ الحالي بصيغة dd/MM/yyyy
  static String todayFormatted() => _dateFormat.format(DateTime.now());

  /// الحصول على الوقت الحالي بصيغة HH:mm
  static String nowTimeFormatted() => _timeFormat.format(DateTime.now());

  /// حساب العمر من تاريخ الميلاد
  static Map<String, int> calculateAge(DateTime? birthDate) {
    if (birthDate == null) return {'years': 0, 'months': 0};
    final now = DateTime.now();
    int years = now.year - birthDate.year;
    int months = now.month - birthDate.month;
    if (months < 0) {
      years--;
      months += 12;
    }
    if (now.day < birthDate.day) {
      months--;
      if (months < 0) {
        years--;
        months += 12;
      }
    }
    return {'years': years < 0 ? 0 : years, 'months': months < 0 ? 0 : months};
  }

  /// عرض العمر بصيغة نصية عربية
  static String formatAge(int years, int months) {
    if (years == 0) {
      return '$months شهر';
    } else if (years < 2) {
      return '$years سنة و$months شهر';
    } else {
      return '$years سنة';
    }
  }

  /// الحصول على اليوم الحالي بالعربية
  static String get arabicToday => formatArabicDate(DateTime.now());

  /// تحويل تاريخ من dd/MM/yyyy إلى ISO
  static String? toIso(String? formattedDate) {
    final date = parseDate(formattedDate);
    if (date == null) return null;
    return _isoFormat.format(date);
  }

  /// مقارنة تاريخين (هل هما في نفس اليوم)
  static bool isSameDay(DateTime? a, DateTime? b) {
    if (a == null || b == null) return false;
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// هل التاريخ اليوم؟
  static bool isToday(DateTime? date) => isSameDay(date, DateTime.now());

  /// قاعدة نيجيلي: آخر دورة − 3 أشهر + 7 أيام + سنة.
  static DateTime naegeleEdd(DateTime lmp) {
    final shifted = DateTime(lmp.year + 1, lmp.month - 3, lmp.day);
    return shifted.add(const Duration(days: 7));
  }
}
