import '../models/models.dart';
import '../utils/jalali.dart';
import 'shift_scheduler.dart';

class DayBreakdown {
  final int workedMinutes;
  final int requiredMinutes;
  final int regularOvertimeMinutes;
  final int holidayOrFridayMinutes;
  final int fridayMinutes;
  final int officialHolidayMinutes;
  final int nightMinutes;
  final int deficitMinutes;
  final bool isFriday;
  final bool isOfficialHoliday;
  final double estimatedDayPay;
  final bool isManualOverride;

  const DayBreakdown({
    required this.workedMinutes,
    required this.requiredMinutes,
    required this.regularOvertimeMinutes,
    required this.holidayOrFridayMinutes,
    required this.fridayMinutes,
    required this.officialHolidayMinutes,
    required this.nightMinutes,
    required this.deficitMinutes,
    required this.isFriday,
    required this.isOfficialHoliday,
    required this.estimatedDayPay,
    required this.isManualOverride,
  });
}

class FormulaLine {
  final String title;
  final String formula;
  final double amount;
  final bool isDeduction;

  const FormulaLine({
    required this.title,
    required this.formula,
    required this.amount,
    this.isDeduction = false,
  });
}

class MonthlyPayrollResult {
  final int year;
  final int month;
  final int presentDays;
  final int absenceDays;
  final int leaveDays;
  final int missionDays;
  final int totalWorkedMinutes;
  final int totalRequiredMinutes;
  final int regularOvertimeMinutes;
  final int holidayOvertimeMinutes;
  final int fridayMinutes;
  final int officialHolidayMinutes;
  final int nightMinutes;
  final int deficitMinutes;

  // اضافات (پرداختی‌ها) به ریال
  final double baseSalary;
  final double housingAllowance;
  final double groceryAllowance;
  final double childAllowance;
  final double managementBonus;
  final double jobBonus;
  final double marriageAllowance;
  final double bonCardAllowance;
  final double monthlyBonus;
  final double supervisionBonus;
  final double seniorityMonthly;
  final double otherFixedAllowances;
  final double otherVariableAllowances;
  final double regularOvertimePay;
  final double holidayOvertimePay;
  final double nightBonusPay;
  final double shiftAllowancePay;
  final double roundingUp;
  final double grossAdditions; // مجموع اضافات

  // کسورات به ریال
  final double prevMonthRounding;
  final double supplementaryInsurance;
  final double savingsFund;
  final double bonCardAdvanceDeduction;
  final double loanDeduction;
  final List<LoanRecord> activeLoans;
  final double deficitDeduction;
  final double unpaidLeaveDeduction;
  final double socialSecurityInsurance; // بیمه تأمین اجتماعی سهم کارگر
  final double employerInsurance; // بیمه سهم کارفرما (جهت گزارش)
  final double incomeTax;
  final double otherDeductions;
  final double totalDeductions;

  // خالص و مأموریت
  final double netPay;
  final double missionTotalCost; // جدا از حقوق پایه
  final List<FormulaLine> formulas;

  const MonthlyPayrollResult({
    required this.year,
    required this.month,
    required this.presentDays,
    required this.absenceDays,
    required this.leaveDays,
    required this.missionDays,
    required this.totalWorkedMinutes,
    required this.totalRequiredMinutes,
    required this.regularOvertimeMinutes,
    required this.holidayOvertimeMinutes,
    required this.fridayMinutes,
    required this.officialHolidayMinutes,
    required this.nightMinutes,
    required this.deficitMinutes,
    required this.baseSalary,
    required this.housingAllowance,
    required this.groceryAllowance,
    required this.childAllowance,
    required this.managementBonus,
    required this.jobBonus,
    required this.marriageAllowance,
    required this.bonCardAllowance,
    required this.monthlyBonus,
    required this.supervisionBonus,
    required this.seniorityMonthly,
    required this.otherFixedAllowances,
    required this.otherVariableAllowances,
    required this.regularOvertimePay,
    required this.holidayOvertimePay,
    required this.nightBonusPay,
    required this.shiftAllowancePay,
    required this.roundingUp,
    required this.grossAdditions,
    required this.prevMonthRounding,
    required this.supplementaryInsurance,
    required this.savingsFund,
    required this.bonCardAdvanceDeduction,
    required this.loanDeduction,
    required this.activeLoans,
    required this.deficitDeduction,
    required this.unpaidLeaveDeduction,
    required this.socialSecurityInsurance,
    required this.employerInsurance,
    required this.incomeTax,
    required this.otherDeductions,
    required this.totalDeductions,
    required this.netPay,
    required this.missionTotalCost,
    required this.formulas,
  });
}

/// موتور مستقل محاسبه حقوق و دستمزد (منطبق با فرمول‌های واقعی قانون کار و فیش حقوقی ایران)
class PayrollEngine {
  static bool isCustomHoliday(JalaliDate d, List<CustomHoliday> list) {
    return list.any((h) => h.year == d.year && h.month == d.month && h.day == d.day);
  }

  /// تحلیل یک روز کاری بر اساس چرخه شیفت، تقویم و قوانین کار
  static DayBreakdown analyzeDay({
    required WorkEntry entry,
    required SalaryConfig config,
    required ShiftPattern pattern,
    required List<CustomHoliday> customHolidays,
  }) {
    final j = entry.jalali;
    final isFriday = j.isFriday || entry.status == DayStatus.friday;
    final isOfficialHoliday =
        j.isOfficialHoliday || isCustomHoliday(j, customHolidays) || entry.status == DayStatus.officialHoliday;

    if (entry.isManualOverride &&
        (entry.manualWorkedMinutes != null ||
            entry.manualOvertimeMinutes != null ||
            entry.manualFridayMinutes != null ||
            entry.manualHolidayMinutes != null)) {
      final w = entry.manualWorkedMinutes ?? entry.netMinutes;
      final regOt = entry.manualOvertimeMinutes ?? 0;
      final fri = entry.manualFridayMinutes ?? 0;
      final hol = entry.manualHolidayMinutes ?? 0;
      final holOrFri = fri + hol;
      final night = entry.manualNightMinutes ?? entry.nightMinutes;
      final pay = entry.manualPayOverride ??
          ((regOt + holOrFri) / 60.0) * config.overtimeHourlyRate +
              (night / 60.0) * config.hourlyRate * config.nightBonusRate;
      return DayBreakdown(
        workedMinutes: w,
        requiredMinutes: (config.dailyStandardHours * 60).round(),
        regularOvertimeMinutes: regOt,
        holidayOrFridayMinutes: holOrFri,
        fridayMinutes: fri,
        officialHolidayMinutes: hol,
        nightMinutes: night,
        deficitMinutes: 0,
        isFriday: isFriday,
        isOfficialHoliday: isOfficialHoliday,
        estimatedDayPay: pay,
        isManualOverride: true,
      );
    }

    final worked = entry.netMinutes;
    final night = entry.nightMinutes;
    final planned = ShiftScheduler.forDate(j, pattern);
    // ساعت موظفی روزانه بر اساس الگوی شیفت یا تنظیمات پایه
    final standardDayMins = (config.dailyStandardHours * 60).round();

    if (entry.status == DayStatus.rest ||
        entry.status == DayStatus.paidLeave ||
        entry.status == DayStatus.companyClosed ||
        entry.status == DayStatus.sickLeave) {
      return DayBreakdown(
        workedMinutes: 0,
        requiredMinutes: 0,
        regularOvertimeMinutes: 0,
        holidayOrFridayMinutes: 0,
        fridayMinutes: 0,
        officialHolidayMinutes: 0,
        nightMinutes: 0,
        deficitMinutes: 0,
        isFriday: isFriday,
        isOfficialHoliday: isOfficialHoliday,
        estimatedDayPay: 0,
        isManualOverride: false,
      );
    }

    // اگر کار در روز جمعه یا تعطیل رسمی باشد (بدون دوباره‌شماری)
    if (isOfficialHoliday || isFriday) {
      final holMins = isOfficialHoliday ? worked : 0;
      final friMins = (!isOfficialHoliday && isFriday) ? worked : 0;
      final pay = (worked / 60.0) * config.overtimeHourlyRate;
      return DayBreakdown(
        workedMinutes: worked,
        requiredMinutes: 0,
        regularOvertimeMinutes: 0,
        holidayOrFridayMinutes: worked,
        fridayMinutes: friMins,
        officialHolidayMinutes: holMins,
        nightMinutes: night,
        deficitMinutes: 0,
        isFriday: isFriday,
        isOfficialHoliday: isOfficialHoliday,
        estimatedDayPay: pay,
        isManualOverride: false,
      );
    }

    // اگر روز استراحت چرخه بود ولی کاربر سر کار رفته -> اضافه‌کاری عادی
    if (planned.isRest && worked > 0) {
      return DayBreakdown(
        workedMinutes: worked,
        requiredMinutes: 0,
        regularOvertimeMinutes: worked,
        holidayOrFridayMinutes: 0,
        fridayMinutes: 0,
        officialHolidayMinutes: 0,
        nightMinutes: night,
        deficitMinutes: 0,
        isFriday: isFriday,
        isOfficialHoliday: isOfficialHoliday,
        estimatedDayPay: (worked / 60.0) * config.overtimeHourlyRate,
        isManualOverride: false,
      );
    }

    final req = planned.expectedNetMinutes > 0 ? standardDayMins : standardDayMins;
    int ot = 0;
    int def = 0;
    if (worked > req) {
      ot = worked - req;
    } else if (worked < req) {
      def = req - worked;
    }

    return DayBreakdown(
      workedMinutes: worked,
      requiredMinutes: req,
      regularOvertimeMinutes: ot,
      holidayOrFridayMinutes: 0,
      fridayMinutes: 0,
      officialHolidayMinutes: 0,
      nightMinutes: night,
      deficitMinutes: def,
      isFriday: isFriday,
      isOfficialHoliday: isOfficialHoliday,
      estimatedDayPay: (ot / 60.0) * config.overtimeHourlyRate,
      isManualOverride: false,
    );
  }

  /// محاسبه مالیات پلکانی حقوق (پشتیبانی از معافیت ۱۴۰۴ و ۱۴۰۵)
  static double calculateTax(double taxableMonthlyRial, double taxFreeMonthlyRial, int legalYear) {
    if (taxableMonthlyRial <= taxFreeMonthlyRial) return 0;
    final excess = taxableMonthlyRial - taxFreeMonthlyRial;
    if (legalYear <= 1404) {
      // پلکان سال ۱۴۰۴ (به ریال): ۲۴۰ تا ۳۰۰ میلیون ۱۰٪ | ۳۰۰ تا ۳۸۰ میلیون ۱۵٪ | ۳۸۰ تا ۵۰۰ میلیون ۲۰٪ | بالاتر ۲۵٪
      var tax = 0.0;
      const b1 = 60000000.0;
      if (excess <= b1) return excess * 0.10;
      tax += b1 * 0.10;
      const b2 = 80000000.0;
      final r2 = excess - b1;
      if (r2 <= b2) return tax + r2 * 0.15;
      tax += b2 * 0.15;
      const b3 = 120000000.0;
      final r3 = r2 - b2;
      if (r3 <= b3) return tax + r3 * 0.20;
      return tax + (r3 - b3) * 0.25;
    } else {
      // پلکان سال ۱۴۰۵ (به ریال): ۴۰۰ تا ۸۰۰ میلیون ۱۰٪ | ۸۰۰ تا ۱۰۰۰ میلیون ۱۵٪ | بالاتر ۲۰٪
      var tax = 0.0;
      const b1 = 400000000.0;
      if (excess <= b1) return excess * 0.10;
      tax += b1 * 0.10;
      const b2 = 200000000.0;
      final r2 = excess - b1;
      if (r2 <= b2) return tax + r2 * 0.15;
      tax += b2 * 0.15;
      return tax + (r2 - b2) * 0.20;
    }
  }

  /// محاسبه کامل حقوق ماهانه
  static MonthlyPayrollResult calculateMonthly({
    required int year,
    required int month,
    required SalaryConfig config,
    required ShiftPattern pattern,
    required List<WorkEntry> entries,
    required List<LeaveRecord> leaves,
    required List<MissionRecord> missions,
    required List<LoanRecord> loans,
    required List<CustomHoliday> customHolidays,
    int? overrideRegularOtMinutes,
    int? overrideHolidayOtMinutes,
  }) {
    final monthEntries = entries.where((e) => e.year == year && e.month == month).toList();
    final monthLeaves = leaves.where((e) => e.year == year && e.month == month).toList();
    final monthMissions = missions.where((e) => e.year == year && e.month == month).toList();

    var worked = 0;
    var reqMins = 0;
    var regOt = 0;
    var holOt = 0;
    var friMins = 0;
    var officialHolMins = 0;
    var nightMins = 0;
    var defMins = 0;
    var presentDays = 0;
    var absenceDays = 0;
    final uniquePresentDates = <String>{};

    for (final e in monthEntries) {
      if (e.status == DayStatus.excusedAbsence || e.status == DayStatus.unexcusedAbsence) {
        absenceDays++;
        continue;
      }
      final bd = analyzeDay(
        entry: e,
        config: config,
        pattern: pattern,
        customHolidays: customHolidays,
      );
      if (bd.workedMinutes > 0) {
        uniquePresentDates.add('${e.year}-${e.month}-${e.day}');
      }
      worked += bd.workedMinutes;
      reqMins += bd.requiredMinutes;
      regOt += bd.regularOvertimeMinutes;
      holOt += bd.holidayOrFridayMinutes;
      friMins += bd.fridayMinutes;
      officialHolMins += bd.officialHolidayMinutes;
      nightMins += bd.nightMinutes;
      defMins += bd.deficitMinutes;
    }
    presentDays = uniquePresentDates.length;

    if (overrideRegularOtMinutes != null) regOt = overrideRegularOtMinutes;
    if (overrideHolidayOtMinutes != null) holOt = overrideHolidayOtMinutes;

    // مرخصی بدون حقوق
    var unpaidLeaveMins = 0;
    var leaveDays = 0;
    for (final lv in monthLeaves) {
      if (!lv.isPaid) unpaidLeaveMins += lv.durationMinutes;
      leaveDays += lv.isHourly ? 0 : 1;
    }

    final missionCost = monthMissions.fold<double>(0, (s, m) => s + m.totalCost);

    final fixedWage = config.fixedWageBase;
    final hourly = config.hourlyRate;
    final otHourly = config.overtimeHourlyRate;

    final regOtPay = (regOt / 60.0) * otHourly;
    final holOtPay = (holOt / 60.0) * otHourly;
    // در صورت دریافت فوق‌العاده نوبت‌کاری (مثلاً ۲۲.۵٪)، جلوگیری از دوباره‌شماری شب‌کاری در نوبت‌کاری چرخشی
    final nightBonusPay = config.shiftAllowanceType > 0
        ? 0.0
        : (nightMins / 60.0) * hourly * config.nightBonusRate;
    final shiftPay = fixedWage * config.shiftAllowanceRate;

    final marriage = config.isMarried ? config.marriageAllowance : 0.0;
    final child = config.childrenCount * config.childAllowancePerChild;

    final grossNoRounding = config.baseMonthlySalary +
        config.housingAllowance +
        config.groceryAllowance +
        child +
        config.managementBonus +
        config.jobBonus +
        marriage +
        config.bonCardAllowance +
        config.monthlyBonus +
        config.supervisionBonus +
        config.seniorityMonthly +
        config.otherFixedAllowances +
        config.otherVariableAllowances +
        regOtPay +
        holOtPay +
        nightBonusPay +
        shiftPay;

    // فرمول دقیق بیمه سهم کارگر مطابق فیش حقوقی: (جمع اضافات - حق اولاد) * ۷٪
    final insurableBase = (grossNoRounding - child).clamp(0.0, double.infinity);
    final insurance = config.applyInsurance ? insurableBase * config.workerInsuranceRate : 0.0;
    final employerIns = insurableBase * config.employerInsuranceRate;

    final deficitDed = (defMins / 60.0) * hourly;
    final unpaidLeaveDed = (unpaidLeaveMins / 60.0) * hourly;

    // مالیات پلکانی (با کسر دو هفتم بیمه سهم کارگر مطابق عرف مالیاتی یا معافیت سالانه)
    final taxableBase = (grossNoRounding - child - insurance).clamp(0.0, double.infinity);
    final tax = config.applyTax
        ? calculateTax(taxableBase, config.taxFreeMonthly, config.legalYear)
        : 0.0;

    // وام‌ها و مساعده فعال در این ماه (بخش کسورات)
    final activeLoans = <LoanRecord>[];
    var loanDed = 0.0;
    for (final l in loans) {
      final inst = l.installmentForMonth(year, month);
      if (inst > 0) {
        activeLoans.add(l);
        loanDed += inst;
      }
    }

    final totalDeductions = config.prevMonthRounding +
        config.supplementaryInsurance +
        config.savingsFund +
        config.bonCardAdvanceDeduction +
        loanDed +
        deficitDed +
        unpaidLeaveDed +
        insurance +
        tax +
        config.otherDeductions;

    final rawNet = grossNoRounding - totalDeductions;
    var roundingUp = 0.0;
    var finalNet = rawNet < 0 ? 0.0 : rawNet;
    if (config.roundNetPayUp && finalNet > 0) {
      final mod = finalNet % 1000.0;
      if (mod > 0) {
        roundingUp = 1000.0 - mod;
        finalNet += roundingUp;
      }
    }

    final formulas = <FormulaLine>[
      FormulaLine(title: 'مزد مبنای ثابت (حکم)', formula: 'پایه + سنوات + فوق‌العاده شغل + سرپرستی + سایر ثابت', amount: fixedWage),
      FormulaLine(title: 'نرخ ساعت عادی', formula: '${fixedWage.round()} ÷ ${config.monthlyStandardHours}', amount: hourly),
      FormulaLine(title: 'نرخ ساعت اضافه‌کاری', formula: '${hourly.round()} × ${config.overtimeMultiplier}', amount: otHourly),
      FormulaLine(title: 'اضافه‌کار عادی', formula: '$regOt دقیقه ÷ ۶۰ × ${otHourly.round()}', amount: regOtPay),
      FormulaLine(title: 'اضافه‌کار تعطیلی / جمعه', formula: '$holOt دقیقه ÷ ۶۰ × ${otHourly.round()}', amount: holOtPay),
      FormulaLine(title: 'نوبت‌کاری (${(config.shiftAllowanceRate * 100).toStringAsFixed(1)}٪)', formula: '${fixedWage.round()} × ${config.shiftAllowanceRate}', amount: shiftPay),
      if (nightBonusPay > 0)
        FormulaLine(title: 'فوق‌العاده شب‌کاری', formula: '$nightMins دقیقه ÷ ۶۰ × نرخ × ${config.nightBonusRate}', amount: nightBonusPay),
      FormulaLine(title: 'بیمه تأمین اجتماعی (۷٪)', formula: '(${grossNoRounding.round()} − ${child.round()}) × ${config.workerInsuranceRate}', amount: insurance, isDeduction: true),
      FormulaLine(title: 'مالیات حقوق پلکانی', formula: 'سقف معافیت: ${config.taxFreeMonthly.round()} ریال', amount: tax, isDeduction: true),
      if (loanDed > 0)
        FormulaLine(title: 'اقساط وام شرکت', formula: '${activeLoans.length} وام فعال در این ماه', amount: loanDed, isDeduction: true),
    ];

    return MonthlyPayrollResult(
      year: year,
      month: month,
      presentDays: presentDays,
      absenceDays: absenceDays,
      leaveDays: leaveDays,
      missionDays: monthMissions.length,
      totalWorkedMinutes: worked,
      totalRequiredMinutes: reqMins > 0 ? reqMins : config.monthlyStandardHours * 60,
      regularOvertimeMinutes: regOt,
      holidayOvertimeMinutes: holOt,
      fridayMinutes: friMins,
      officialHolidayMinutes: officialHolMins,
      nightMinutes: nightMins,
      deficitMinutes: defMins,
      baseSalary: config.baseMonthlySalary,
      housingAllowance: config.housingAllowance,
      groceryAllowance: config.groceryAllowance,
      childAllowance: child,
      managementBonus: config.managementBonus,
      jobBonus: config.jobBonus,
      marriageAllowance: marriage,
      bonCardAllowance: config.bonCardAllowance,
      monthlyBonus: config.monthlyBonus,
      supervisionBonus: config.supervisionBonus,
      seniorityMonthly: config.seniorityMonthly,
      otherFixedAllowances: config.otherFixedAllowances,
      otherVariableAllowances: config.otherVariableAllowances,
      regularOvertimePay: regOtPay,
      holidayOvertimePay: holOtPay,
      nightBonusPay: nightBonusPay,
      shiftAllowancePay: shiftPay,
      roundingUp: roundingUp,
      grossAdditions: grossNoRounding + roundingUp,
      prevMonthRounding: config.prevMonthRounding,
      supplementaryInsurance: config.supplementaryInsurance,
      savingsFund: config.savingsFund,
      bonCardAdvanceDeduction: config.bonCardAdvanceDeduction,
      loanDeduction: loanDed,
      activeLoans: activeLoans,
      deficitDeduction: deficitDed,
      unpaidLeaveDeduction: unpaidLeaveDed,
      socialSecurityInsurance: insurance,
      employerInsurance: employerIns,
      incomeTax: tax,
      otherDeductions: config.otherDeductions,
      totalDeductions: totalDeductions,
      netPay: finalNet,
      missionTotalCost: missionCost,
      formulas: formulas,
    );
  }
}
