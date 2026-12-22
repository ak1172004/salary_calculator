/// تقویم شمسی کامل همراه با تشخیص جمعه و تعطیلات رسمی ایران
class JalaliDate {
  final int year;
  final int month;
  final int day;

  const JalaliDate(this.year, this.month, this.day);

  static const List<String> monthNames = [
    'فروردین',
    'اردیبهشت',
    'خرداد',
    'تیر',
    'مرداد',
    'شهریور',
    'مهر',
    'آبان',
    'آذر',
    'دی',
    'بهمن',
    'اسفند',
  ];

  static const List<String> weekDayNames = [
    'دوشنبه',
    'سه‌شنبه',
    'چهارشنبه',
    'پنج‌شنبه',
    'جمعه',
    'شنبه',
    'یک‌شنبه',
  ];

  /// تعطیلات رسمی ثابت شمسی ایران (ماه-روز)
  static const Map<String, String> fixedOfficialHolidays = {
    '1-1': 'عید نوروز',
    '1-2': 'عید نوروز',
    '1-3': 'عید نوروز',
    '1-4': 'عید نوروز',
    '1-12': 'روز جمهوری اسلامی',
    '1-13': 'روز طبیعت (سیزده‌بدر)',
    '3-14': 'رحلت امام خمینی',
    '3-15': 'قیام ۱۵ خرداد',
    '11-22': 'پیروزی انقلاب اسلامی',
    '12-29': 'ملی شدن صنعت نفت',
  };

  /// تعطیلات رسمی متغیر قمری مهم در ۱۴۰۴ و ۱۴۰۵ (قابل ویرایش در برنامه)
  static const Map<String, String> seededLunarHolidays = {
    '1404-1-11': 'عید فطر',
    '1404-1-12': 'تعطیل عید فطر',
    '1404-2-4': 'شهادت امام جعفر صادق',
    '1404-3-16': 'عید قربان',
    '1404-3-24': 'عید غدیر خم',
    '1404-4-14': 'تاسوعای حسینی',
    '1404-4-15': 'عاشورای حسینی',
    '1404-5-23': 'اربعین حسینی',
    '1404-5-31': 'رحلت پیامبر و شهادت امام حسن',
    '1404-6-2': 'شهادت امام رضا',
    '1404-6-10': 'شهادت امام حسن عسکری',
    '1404-6-19': 'ولادت پیامبر و امام صادق',
    '1404-9-3': 'شهادت حضرت فاطمه',
    '1404-10-13': 'ولادت حضرت علی',
    '1404-10-27': 'مبعث پیامبر',
    '1404-11-15': 'ولادت امام زمان',
    '1404-12-20': 'شهادت حضرت علی',
    '1404-12-29': 'عید فطر / ملی شدن نفت',
    '1405-1-1': 'عید نوروز / عید فطر',
    '1405-3-6': 'عید قربان',
    '1405-3-14': 'عید غدیر / رحلت امام',
    '1405-4-4': 'تاسوعای حسینی',
    '1405-4-5': 'عاشورای حسینی',
    '1405-5-13': 'اربعین حسینی',
    '1405-5-21': 'رحلت پیامبر',
    '1405-5-23': 'شهادت امام رضا',
    '1405-5-31': 'شهادت امام حسن عسکری',
    '1405-6-9': 'ولادت پیامبر و امام صادق',
    '1405-8-23': 'شهادت حضرت فاطمه',
    '1405-10-3': 'ولادت حضرت علی',
    '1405-10-17': 'مبعث پیامبر',
    '1405-11-4': 'ولادت امام زمان',
    '1405-12-10': 'شهادت حضرت علی',
  };

  String get monthName => monthNames[month - 1];
  String get key => '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
  String get unpaddedKey => '$year-$month-$day';
  String get monthDayKey => '$month-$day';
  int get ymIndex => year * 12 + (month - 1);

  factory JalaliDate.now() => JalaliDate.fromDateTime(DateTime.now());

  factory JalaliDate.fromDateTime(DateTime date) {
    final g = _gregorianToJalali(date.year, date.month, date.day);
    return JalaliDate(g[0], g[1], g[2]);
  }

  DateTime toDateTime() {
    final g = _jalaliToGregorian(year, month, day);
    return DateTime(g[0], g[1], g[2]);
  }

  /// اختلاف روز بین this و other (مثبت یعنی this جلوتر است)
  int daysDifference(JalaliDate other) {
    return toDateTime().difference(other.toDateTime()).inDays;
  }

  JalaliDate addDays(int delta) {
    return JalaliDate.fromDateTime(toDateTime().add(Duration(days: delta)));
  }

  int get weekDay => toDateTime().weekday;
  bool get isFriday => weekDay == DateTime.friday;
  String get weekDayName => weekDayNames[weekDay - 1];

  String? get officialHolidayName =>
      fixedOfficialHolidays[monthDayKey] ?? seededLunarHolidays[unpaddedKey];

  bool get isOfficialHoliday => officialHolidayName != null;

  String formatFull() => '$weekDayName $day $monthName $year';
  String formatShort() => '$day $monthName';

  static int monthLength(int year, int month) {
    if (month <= 6) return 31;
    if (month <= 11) return 30;
    return isLeapYear(year) ? 30 : 29;
  }

  static bool isLeapYear(int year) {
    final a = year > 0 ? year : year + 1;
    final b = a % 33;
    return b == 1 || b == 5 || b == 9 || b == 13 || b == 17 || b == 22 || b == 26 || b == 30;
  }

  static List<int> _gregorianToJalali(int gy, int gm, int gd) {
    const gDaysInMonth = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];
    final gy2 = (gm > 2) ? (gy + 1) : gy;
    var days = 355666 + (365 * gy) + ((gy2 + 3) ~/ 4) - ((gy2 + 99) ~/ 100) + ((gy2 + 399) ~/ 400) + gd + gDaysInMonth[gm - 1];
    var jy = -1595 + (33 * (days ~/ 12053));
    days %= 12053;
    jy += 4 * (days ~/ 1461);
    days %= 1461;
    if (days > 365) {
      jy += (days - 1) ~/ 365;
      days = (days - 1) % 365;
    }
    int jm;
    int jd;
    if (days < 186) {
      jm = 1 + (days ~/ 31);
      jd = 1 + (days % 31);
    } else {
      jm = 7 + ((days - 186) ~/ 30);
      jd = 1 + ((days - 186) % 30);
    }
    return [jy, jm, jd];
  }

  static List<int> _jalaliToGregorian(int jy, int jm, int jd) {
    jy += 1595;
    var days = -355668 + (365 * jy) + ((jy ~/ 33) * 8) + (((jy % 33) + 3) ~/ 4) + jd + ((jm < 7) ? (jm - 1) * 31 : ((jm - 7) * 30) + 186);
    var gy = 400 * (days ~/ 146097);
    days %= 146097;
    if (days > 36524) {
      gy += 100 * (--days ~/ 36524);
      days %= 36524;
      if (days >= 365) days++;
    }
    gy += 4 * (days ~/ 1461);
    days %= 1461;
    if (days > 365) {
      gy += (days - 1) ~/ 365;
      days = (days - 1) % 365;
    }
    var gd = days + 1;
    final salA = [0, 31, ((gy % 4 == 0 && gy % 100 != 0) || (gy % 400 == 0)) ? 29 : 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    var gm = 0;
    while (gm < 13 && gd > salA[gm]) {
      gd -= salA[gm];
      gm++;
    }
    return [gy, gm, gd];
  }
}
