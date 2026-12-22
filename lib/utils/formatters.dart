enum CurrencyUnit { rial, toman }

class FaFormat {
  static const _faDigits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];

  static String toPersianDigits(String input) {
    final b = StringBuffer();
    for (var i = 0; i < input.length; i++) {
      final code = input.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        b.write(_faDigits[code - 48]);
      } else {
        b.write(input[i]);
      }
    }
    return b.toString();
  }

  static String toEnglishDigits(String input) {
    const fa = '۰۱۲۳۴۵۶۷۸۹';
    const ar = '٠١٢٣٤٥٦٧٨٩';
    final b = StringBuffer();
    for (var i = 0; i < input.length; i++) {
      final ch = input[i];
      final fi = fa.indexOf(ch);
      final ai = ar.indexOf(ch);
      if (fi >= 0) {
        b.write(fi);
      } else if (ai >= 0) {
        b.write(ai);
      } else {
        b.write(ch);
      }
    }
    return b.toString();
  }

  /// قالب‌بندی مبلغ ذخیره شده به ریال بر اساس واحد انتخابی کاربر (ریال یا تومان)
  static String money(
    num rialAmount, {
    CurrencyUnit unit = CurrencyUnit.rial,
    bool withUnit = true,
    bool persian = true,
  }) {
    final val = unit == CurrencyUnit.toman ? (rialAmount / 10.0) : rialAmount;
    final isNeg = val < 0;
    final raw = val.round().abs().toString();
    final buf = StringBuffer();
    for (var i = 0; i < raw.length; i++) {
      if (i > 0 && (raw.length - i) % 3 == 0) buf.write(',');
      buf.write(raw[i]);
    }
    var out = persian ? toPersianDigits(buf.toString()) : buf.toString();
    if (isNeg) out = '-$out';
    if (!withUnit) return out;
    return '$out ${unit == CurrencyUnit.toman ? 'تومان' : 'ریال'}';
  }

  static String rial(num amount, {bool withUnit = true}) =>
      money(amount, unit: CurrencyUnit.rial, withUnit: withUnit);

  static String minutesToHm(int totalMinutes) {
    final neg = totalMinutes < 0;
    final abs = totalMinutes.abs();
    final h = abs ~/ 60;
    final m = abs % 60;
    return '${neg ? '-' : ''}${toPersianDigits('$h:${m.toString().padLeft(2, '0')}')}';
  }

  static String time(int hour, int minute) =>
      toPersianDigits('${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}');

  static double parseNum(String text) {
    final cleaned = toEnglishDigits(text)
        .replaceAll(',', '')
        .replaceAll('،', '')
        .replaceAll(' ', '')
        .replaceAll('_', '');
    return double.tryParse(cleaned) ?? 0;
  }

  static int parseInt(String text, {int fallback = 0}) =>
      parseNum(text).round() == 0 && text.trim().isEmpty ? fallback : parseNum(text).round();
}
