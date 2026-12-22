import '../models/models.dart';
import '../utils/jalali.dart';

class PlannedShift {
  final ShiftKind kind;
  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;
  final int breakMinutes;
  final bool isRest;

  const PlannedShift({
    required this.kind,
    required this.startHour,
    required this.startMinute,
    required this.endHour,
    required this.endMinute,
    required this.breakMinutes,
    this.isRest = false,
  });

  int get expectedGrossMinutes {
    if (isRest) return 0;
    final s = startHour * 60 + startMinute;
    var e = endHour * 60 + endMinute;
    if (e <= s) e += 24 * 60;
    return e - s;
  }

  int get expectedNetMinutes {
    if (isRest) return 0;
    final n = expectedGrossMinutes - breakMinutes;
    return n < 0 ? 0 : n;
  }
}

/// محاسبه خودکار شیفت برنامه‌ریزی‌شده برای هر تاریخ شمسی بر اساس الگوی چرخه
class ShiftScheduler {
  static PlannedShift forDate(JalaliDate date, ShiftPattern pattern) {
    final len = pattern.cycleLength;
    if (len <= 0) {
      return PlannedShift(
        kind: ShiftKind.morning,
        startHour: pattern.morningStartHour,
        startMinute: pattern.morningStartMinute,
        endHour: pattern.morningEndHour,
        endMinute: pattern.morningEndMinute,
        breakMinutes: pattern.defaultBreakMinutes,
      );
    }

    final start = JalaliDate(pattern.startYear, pattern.startMonth, pattern.startDay);
    var offset = date.daysDifference(start) % len;
    if (offset < 0) offset += len;

    // 1. شیفت صبح
    if (offset < pattern.morningDays) {
      return PlannedShift(
        kind: ShiftKind.morning,
        startHour: pattern.morningStartHour,
        startMinute: pattern.morningStartMinute,
        endHour: pattern.morningEndHour,
        endMinute: pattern.morningEndMinute,
        breakMinutes: pattern.defaultBreakMinutes,
      );
    }
    offset -= pattern.morningDays;

    // 2. استراحت بعد از صبح
    if (offset < pattern.restAfterMorning) {
      return PlannedShift(
        kind: ShiftKind.rest,
        startHour: 0,
        startMinute: 0,
        endHour: 0,
        endMinute: 0,
        breakMinutes: 0,
        isRest: true,
      );
    }
    offset -= pattern.restAfterMorning;

    // 3. شیفت عصر (در صورت تعریف)
    if (offset < pattern.afternoonDays) {
      return PlannedShift(
        kind: ShiftKind.afternoon,
        startHour: pattern.afternoonStartHour,
        startMinute: pattern.afternoonStartMinute,
        endHour: pattern.afternoonEndHour,
        endMinute: pattern.afternoonEndMinute,
        breakMinutes: pattern.defaultBreakMinutes,
      );
    }
    offset -= pattern.afternoonDays;

    // 4. شیفت شب
    if (offset < pattern.nightDays) {
      return PlannedShift(
        kind: ShiftKind.night,
        startHour: pattern.nightStartHour,
        startMinute: pattern.nightStartMinute,
        endHour: pattern.nightEndHour,
        endMinute: pattern.nightEndMinute,
        breakMinutes: pattern.defaultBreakMinutes,
      );
    }

    // 5. استراحت بعد از شب
    return PlannedShift(
      kind: ShiftKind.rest,
      startHour: 0,
      startMinute: 0,
      endHour: 0,
      endMinute: 0,
      breakMinutes: 0,
      isRest: true,
    );
  }
}
