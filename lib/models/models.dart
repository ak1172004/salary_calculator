import '../utils/jalali.dart';

/// پروفایل کاری مستقل
class WorkProfile {
  final int? id;
  final String name;
  final String companyName;
  final String personnelCode;
  final String adminPasswordHash;
  final String adminSalt;
  final String recoveryQuestion;
  final String recoveryAnswerHash;
  final int autoLockMinutes;
  final int failedAttempts;
  final String? lockedUntil;
  final String createdAt;

  const WorkProfile({
    this.id,
    required this.name,
    this.companyName = '',
    this.personnelCode = '',
    required this.adminPasswordHash,
    required this.adminSalt,
    this.recoveryQuestion = 'نام اولین شرکت محل کار؟',
    required this.recoveryAnswerHash,
    this.autoLockMinutes = 5,
    this.failedAttempts = 0,
    this.lockedUntil,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'company_name': companyName,
        'personnel_code': personnelCode,
        'admin_password_hash': adminPasswordHash,
        'admin_salt': adminSalt,
        'recovery_question': recoveryQuestion,
        'recovery_answer_hash': recoveryAnswerHash,
        'auto_lock_minutes': autoLockMinutes,
        'failed_attempts': failedAttempts,
        'locked_until': lockedUntil,
        'created_at': createdAt,
      };

  factory WorkProfile.fromMap(Map<String, dynamic> m) => WorkProfile(
        id: m['id'] as int?,
        name: (m['name'] ?? '') as String,
        companyName: (m['company_name'] ?? '') as String,
        personnelCode: (m['personnel_code'] ?? '') as String,
        adminPasswordHash: (m['admin_password_hash'] ?? '') as String,
        adminSalt: (m['admin_salt'] ?? '') as String,
        recoveryQuestion: (m['recovery_question'] ?? '') as String,
        recoveryAnswerHash: (m['recovery_answer_hash'] ?? '') as String,
        autoLockMinutes: (m['auto_lock_minutes'] ?? 5) as int,
        failedAttempts: (m['failed_attempts'] ?? 0) as int,
        lockedUntil: m['locked_until'] as String?,
        createdAt: (m['created_at'] ?? '') as String,
      );
}

/// پارامترهای قانونی هر سال (مبالغ به ریال)
class LegalYearRule {
  final int year;
  final String label;
  final double minMonthlySalary;
  final double housingAllowance;
  final double groceryAllowance;
  final double marriageAllowance;
  final double childAllowancePerChild;
  final double seniorityMonthly;
  final int monthlyStandardHours;
  final double dailyStandardHours;
  final double overtimeMultiplier;
  final double nightBonusRate;
  final double shiftRate1; // صبح و عصر ۱۰٪
  final double shiftRate2; // صبح، عصر و شب ۱۵٪
  final double shiftRate3; // صبح و شب ۲۲.۵٪
  final double fridayBonusRate;
  final double holidayBonusRate;
  final double workerInsuranceRate;
  final double employerInsuranceRate;
  final double taxFreeMonthly;

  const LegalYearRule({
    required this.year,
    required this.label,
    required this.minMonthlySalary,
    required this.housingAllowance,
    required this.groceryAllowance,
    required this.marriageAllowance,
    required this.childAllowancePerChild,
    required this.seniorityMonthly,
    this.monthlyStandardHours = 220,
    this.dailyStandardHours = 7.33,
    this.overtimeMultiplier = 1.4,
    this.nightBonusRate = 0.35,
    this.shiftRate1 = 0.10,
    this.shiftRate2 = 0.15,
    this.shiftRate3 = 0.225,
    this.fridayBonusRate = 0.40,
    this.holidayBonusRate = 0.40,
    this.workerInsuranceRate = 0.07,
    this.employerInsuranceRate = 0.23,
    required this.taxFreeMonthly,
  });

  static const LegalYearRule year1404 = LegalYearRule(
    year: 1404,
    label: 'قانون کار ۱۴۰۴',
    minMonthlySalary: 103909680,
    housingAllowance: 9000000,
    groceryAllowance: 22000000,
    marriageAllowance: 5000000,
    childAllowancePerChild: 10390965,
    seniorityMonthly: 2820000,
    taxFreeMonthly: 240000000,
  );

  static const LegalYearRule year1405 = LegalYearRule(
    year: 1405,
    label: 'قانون کار ۱۴۰۵',
    minMonthlySalary: 166255500,
    housingAllowance: 30000000,
    groceryAllowance: 22000000,
    marriageAllowance: 5000000,
    childAllowancePerChild: 16625550,
    seniorityMonthly: 5000000,
    taxFreeMonthly: 400000000,
  );

  Map<String, dynamic> toMap() => {
        'year': year,
        'label': label,
        'min_monthly_salary': minMonthlySalary,
        'housing_allowance': housingAllowance,
        'grocery_allowance': groceryAllowance,
        'marriage_allowance': marriageAllowance,
        'child_allowance_per_child': childAllowancePerChild,
        'seniority_monthly': seniorityMonthly,
        'monthly_standard_hours': monthlyStandardHours,
        'daily_standard_hours': dailyStandardHours,
        'overtime_multiplier': overtimeMultiplier,
        'night_bonus_rate': nightBonusRate,
        'shift_rate_1': shiftRate1,
        'shift_rate_2': shiftRate2,
        'shift_rate_3': shiftRate3,
        'friday_bonus_rate': fridayBonusRate,
        'holiday_bonus_rate': holidayBonusRate,
        'worker_insurance_rate': workerInsuranceRate,
        'employer_insurance_rate': employerInsuranceRate,
        'tax_free_monthly': taxFreeMonthly,
      };

  factory LegalYearRule.fromMap(Map<String, dynamic> m) => LegalYearRule(
        year: (m['year'] ?? 1405) as int,
        label: (m['label'] ?? '') as String,
        minMonthlySalary: (m['min_monthly_salary'] ?? 166255500).toDouble(),
        housingAllowance: (m['housing_allowance'] ?? 30000000).toDouble(),
        groceryAllowance: (m['grocery_allowance'] ?? 22000000).toDouble(),
        marriageAllowance: (m['marriage_allowance'] ?? 5000000).toDouble(),
        childAllowancePerChild: (m['child_allowance_per_child'] ?? 16625550).toDouble(),
        seniorityMonthly: (m['seniority_monthly'] ?? 5000000).toDouble(),
        monthlyStandardHours: (m['monthly_standard_hours'] ?? 220) as int,
        dailyStandardHours: (m['daily_standard_hours'] ?? 7.33).toDouble(),
        overtimeMultiplier: (m['overtime_multiplier'] ?? 1.4).toDouble(),
        nightBonusRate: (m['night_bonus_rate'] ?? 0.35).toDouble(),
        shiftRate1: (m['shift_rate_1'] ?? 0.10).toDouble(),
        shiftRate2: (m['shift_rate_2'] ?? 0.15).toDouble(),
        shiftRate3: (m['shift_rate_3'] ?? 0.225).toDouble(),
        fridayBonusRate: (m['friday_bonus_rate'] ?? 0.40).toDouble(),
        holidayBonusRate: (m['holiday_bonus_rate'] ?? 0.40).toDouble(),
        workerInsuranceRate: (m['worker_insurance_rate'] ?? 0.07).toDouble(),
        employerInsuranceRate: (m['employer_insurance_rate'] ?? 0.23).toDouble(),
        taxFreeMonthly: (m['tax_free_monthly'] ?? 400000000).toDouble(),
      );
}

/// تنظیمات حقوقی هر پروفایل (همه مبالغ به ریال)
class SalaryConfig {
  final int profileId;
  final int legalYear;
  final double baseMonthlySalary;
  final double seniorityMonthly;
  final double jobBonus; // فوق‌العاده شغل
  final double supervisionBonus; // حق سرپرستی / سرکارگری
  final double managementBonus; // پاداش مدیریت
  final double monthlyBonus; // پاداش ماهانه
  final double housingAllowance;
  final double groceryAllowance;
  final bool isMarried;
  final double marriageAllowance;
  final int childrenCount;
  final double childAllowancePerChild;
  final double bonCardAllowance; // بن کارت (در اضافات و در کسورات مساعده بن کارت)
  final double otherFixedAllowances;
  final double otherVariableAllowances;
  /// 0 = بدون نوبت‌کاری، 1 = ۱۰٪، 2 = ۱۵٪، 3 = ۲۲.۵٪ (صبح و شب)
  final int shiftAllowanceType;
  final int monthlyStandardHours;
  final double dailyStandardHours;
  final double overtimeMultiplier;
  final double nightBonusRate;
  final double fridayBonusRate;
  final double holidayBonusRate;
  final bool applyInsurance;
  final double workerInsuranceRate;
  final double employerInsuranceRate;
  final bool applyTax;
  final double taxFreeMonthly;
  final double supplementaryInsurance; // بیمه تکمیلی
  final double savingsFund; // صندوق قرض‌الحسنه شرکت
  final double bonCardAdvanceDeduction; // مساعده بن کارت
  final double prevMonthRounding; // کسر روندینگ ماه قبل
  final double otherDeductions;
  final bool roundNetPayUp; // روند به بالای ۱۰۰۰ ریال
  final int annualLeaveQuotaMinutes; // پیش‌فرض ۲۶ روز × ۴۴۰ دقیقه
  final int leaveBalanceAdjustmentMinutes;
  final bool showInToman;

  const SalaryConfig({
    required this.profileId,
    this.legalYear = 1405,
    this.baseMonthlySalary = 166255500,
    this.seniorityMonthly = 5000000,
    this.jobBonus = 0,
    this.supervisionBonus = 0,
    this.managementBonus = 0,
    this.monthlyBonus = 0,
    this.housingAllowance = 30000000,
    this.groceryAllowance = 22000000,
    this.isMarried = false,
    this.marriageAllowance = 5000000,
    this.childrenCount = 0,
    this.childAllowancePerChild = 16625550,
    this.bonCardAllowance = 0,
    this.otherFixedAllowances = 0,
    this.otherVariableAllowances = 0,
    this.shiftAllowanceType = 3,
    this.monthlyStandardHours = 220,
    this.dailyStandardHours = 7.33,
    this.overtimeMultiplier = 1.4,
    this.nightBonusRate = 0.35,
    this.fridayBonusRate = 0.40,
    this.holidayBonusRate = 0.40,
    this.applyInsurance = true,
    this.workerInsuranceRate = 0.07,
    this.employerInsuranceRate = 0.23,
    this.applyTax = true,
    this.taxFreeMonthly = 400000000,
    this.supplementaryInsurance = 0,
    this.savingsFund = 0,
    this.bonCardAdvanceDeduction = 0,
    this.prevMonthRounding = 0,
    this.otherDeductions = 0,
    this.roundNetPayUp = true,
    this.annualLeaveQuotaMinutes = 11440,
    this.leaveBalanceAdjustmentMinutes = 0,
    this.showInToman = false,
  });

  /// مزد مبنای ثابت (حکم) مطابق فیش حقوقی: پایه + سنوات + فوق‌العاده شغل + سرپرستی
  double get fixedWageBase =>
      baseMonthlySalary + seniorityMonthly + jobBonus + supervisionBonus + otherFixedAllowances;

  double get hourlyRate =>
      monthlyStandardHours > 0 ? fixedWageBase / monthlyStandardHours : 0;

  double get dailyRate => fixedWageBase / 30.0;

  double get overtimeHourlyRate => hourlyRate * overtimeMultiplier;

  double get shiftAllowanceRate {
    switch (shiftAllowanceType) {
      case 1:
        return 0.10;
      case 2:
        return 0.15;
      case 3:
        return 0.225;
      default:
        return 0.0;
    }
  }

  /// الگوی واقعی فیش حقوقی دی ۱۴۰۴ (برای تست یا بارگذاری سریع)
  factory SalaryConfig.sample1404(int profileId) => SalaryConfig(
        profileId: profileId,
        legalYear: 1404,
        baseMonthlySalary: 160946000,
        seniorityMonthly: 27676782,
        jobBonus: 1610400,
        supervisionBonus: 1610400,
        managementBonus: 2737680,
        monthlyBonus: 1932480,
        housingAllowance: 9000000,
        groceryAllowance: 22000000,
        isMarried: true,
        marriageAllowance: 5000000,
        childrenCount: 2,
        childAllowancePerChild: 10390965,
        bonCardAllowance: 30000000,
        shiftAllowanceType: 3,
        monthlyStandardHours: 220,
        dailyStandardHours: 7.33,
        overtimeMultiplier: 1.4,
        taxFreeMonthly: 240000000,
        supplementaryInsurance: 2500000,
        savingsFund: 6000000,
        bonCardAdvanceDeduction: 30000000,
        prevMonthRounding: 458,
      );

  SalaryConfig copyWith({
    int? legalYear,
    double? baseMonthlySalary,
    double? seniorityMonthly,
    double? jobBonus,
    double? supervisionBonus,
    double? managementBonus,
    double? monthlyBonus,
    double? housingAllowance,
    double? groceryAllowance,
    bool? isMarried,
    double? marriageAllowance,
    int? childrenCount,
    double? childAllowancePerChild,
    double? bonCardAllowance,
    double? otherFixedAllowances,
    double? otherVariableAllowances,
    int? shiftAllowanceType,
    int? monthlyStandardHours,
    double? dailyStandardHours,
    double? overtimeMultiplier,
    double? nightBonusRate,
    double? fridayBonusRate,
    double? holidayBonusRate,
    bool? applyInsurance,
    double? workerInsuranceRate,
    double? employerInsuranceRate,
    bool? applyTax,
    double? taxFreeMonthly,
    double? supplementaryInsurance,
    double? savingsFund,
    double? bonCardAdvanceDeduction,
    double? prevMonthRounding,
    double? otherDeductions,
    bool? roundNetPayUp,
    int? annualLeaveQuotaMinutes,
    int? leaveBalanceAdjustmentMinutes,
    bool? showInToman,
  }) =>
      SalaryConfig(
        profileId: profileId,
        legalYear: legalYear ?? this.legalYear,
        baseMonthlySalary: baseMonthlySalary ?? this.baseMonthlySalary,
        seniorityMonthly: seniorityMonthly ?? this.seniorityMonthly,
        jobBonus: jobBonus ?? this.jobBonus,
        supervisionBonus: supervisionBonus ?? this.supervisionBonus,
        managementBonus: managementBonus ?? this.managementBonus,
        monthlyBonus: monthlyBonus ?? this.monthlyBonus,
        housingAllowance: housingAllowance ?? this.housingAllowance,
        groceryAllowance: groceryAllowance ?? this.groceryAllowance,
        isMarried: isMarried ?? this.isMarried,
        marriageAllowance: marriageAllowance ?? this.marriageAllowance,
        childrenCount: childrenCount ?? this.childrenCount,
        childAllowancePerChild: childAllowancePerChild ?? this.childAllowancePerChild,
        bonCardAllowance: bonCardAllowance ?? this.bonCardAllowance,
        otherFixedAllowances: otherFixedAllowances ?? this.otherFixedAllowances,
        otherVariableAllowances: otherVariableAllowances ?? this.otherVariableAllowances,
        shiftAllowanceType: shiftAllowanceType ?? this.shiftAllowanceType,
        monthlyStandardHours: monthlyStandardHours ?? this.monthlyStandardHours,
        dailyStandardHours: dailyStandardHours ?? this.dailyStandardHours,
        overtimeMultiplier: overtimeMultiplier ?? this.overtimeMultiplier,
        nightBonusRate: nightBonusRate ?? this.nightBonusRate,
        fridayBonusRate: fridayBonusRate ?? this.fridayBonusRate,
        holidayBonusRate: holidayBonusRate ?? this.holidayBonusRate,
        applyInsurance: applyInsurance ?? this.applyInsurance,
        workerInsuranceRate: workerInsuranceRate ?? this.workerInsuranceRate,
        employerInsuranceRate: employerInsuranceRate ?? this.employerInsuranceRate,
        applyTax: applyTax ?? this.applyTax,
        taxFreeMonthly: taxFreeMonthly ?? this.taxFreeMonthly,
        supplementaryInsurance: supplementaryInsurance ?? this.supplementaryInsurance,
        savingsFund: savingsFund ?? this.savingsFund,
        bonCardAdvanceDeduction: bonCardAdvanceDeduction ?? this.bonCardAdvanceDeduction,
        prevMonthRounding: prevMonthRounding ?? this.prevMonthRounding,
        otherDeductions: otherDeductions ?? this.otherDeductions,
        roundNetPayUp: roundNetPayUp ?? this.roundNetPayUp,
        annualLeaveQuotaMinutes: annualLeaveQuotaMinutes ?? this.annualLeaveQuotaMinutes,
        leaveBalanceAdjustmentMinutes: leaveBalanceAdjustmentMinutes ?? this.leaveBalanceAdjustmentMinutes,
        showInToman: showInToman ?? this.showInToman,
      );

  Map<String, dynamic> toMap() => {
        'profile_id': profileId,
        'legal_year': legalYear,
        'base_monthly_salary': baseMonthlySalary,
        'seniority_monthly': seniorityMonthly,
        'job_bonus': jobBonus,
        'supervision_bonus': supervisionBonus,
        'management_bonus': managementBonus,
        'monthly_bonus': monthlyBonus,
        'housing_allowance': housingAllowance,
        'grocery_allowance': groceryAllowance,
        'is_married': isMarried ? 1 : 0,
        'marriage_allowance': marriageAllowance,
        'children_count': childrenCount,
        'child_allowance_per_child': childAllowancePerChild,
        'bon_card_allowance': bonCardAllowance,
        'other_fixed_allowances': otherFixedAllowances,
        'other_variable_allowances': otherVariableAllowances,
        'shift_allowance_type': shiftAllowanceType,
        'monthly_standard_hours': monthlyStandardHours,
        'daily_standard_hours': dailyStandardHours,
        'overtime_multiplier': overtimeMultiplier,
        'night_bonus_rate': nightBonusRate,
        'friday_bonus_rate': fridayBonusRate,
        'holiday_bonus_rate': holidayBonusRate,
        'apply_insurance': applyInsurance ? 1 : 0,
        'worker_insurance_rate': workerInsuranceRate,
        'employer_insurance_rate': employerInsuranceRate,
        'apply_tax': applyTax ? 1 : 0,
        'tax_free_monthly': taxFreeMonthly,
        'supplementary_insurance': supplementaryInsurance,
        'savings_fund': savingsFund,
        'bon_card_advance_deduction': bonCardAdvanceDeduction,
        'prev_month_rounding': prevMonthRounding,
        'other_deductions': otherDeductions,
        'round_net_pay_up': roundNetPayUp ? 1 : 0,
        'annual_leave_quota_minutes': annualLeaveQuotaMinutes,
        'leave_balance_adjustment_minutes': leaveBalanceAdjustmentMinutes,
        'show_in_toman': showInToman ? 1 : 0,
      };

  factory SalaryConfig.fromMap(Map<String, dynamic> m) => SalaryConfig(
        profileId: (m['profile_id'] ?? 1) as int,
        legalYear: (m['legal_year'] ?? 1405) as int,
        baseMonthlySalary: (m['base_monthly_salary'] ?? 166255500).toDouble(),
        seniorityMonthly: (m['seniority_monthly'] ?? 0).toDouble(),
        jobBonus: (m['job_bonus'] ?? 0).toDouble(),
        supervisionBonus: (m['supervision_bonus'] ?? 0).toDouble(),
        managementBonus: (m['management_bonus'] ?? 0).toDouble(),
        monthlyBonus: (m['monthly_bonus'] ?? 0).toDouble(),
        housingAllowance: (m['housing_allowance'] ?? 30000000).toDouble(),
        groceryAllowance: (m['grocery_allowance'] ?? 22000000).toDouble(),
        isMarried: (m['is_married'] ?? 0) == 1,
        marriageAllowance: (m['marriage_allowance'] ?? 5000000).toDouble(),
        childrenCount: (m['children_count'] ?? 0) as int,
        childAllowancePerChild: (m['child_allowance_per_child'] ?? 16625550).toDouble(),
        bonCardAllowance: (m['bon_card_allowance'] ?? 0).toDouble(),
        otherFixedAllowances: (m['other_fixed_allowances'] ?? 0).toDouble(),
        otherVariableAllowances: (m['other_variable_allowances'] ?? 0).toDouble(),
        shiftAllowanceType: (m['shift_allowance_type'] ?? 3) as int,
        monthlyStandardHours: (m['monthly_standard_hours'] ?? 220) as int,
        dailyStandardHours: (m['daily_standard_hours'] ?? 7.33).toDouble(),
        overtimeMultiplier: (m['overtime_multiplier'] ?? 1.4).toDouble(),
        nightBonusRate: (m['night_bonus_rate'] ?? 0.35).toDouble(),
        fridayBonusRate: (m['friday_bonus_rate'] ?? 0.40).toDouble(),
        holidayBonusRate: (m['holiday_bonus_rate'] ?? 0.40).toDouble(),
        applyInsurance: (m['apply_insurance'] ?? 1) == 1,
        workerInsuranceRate: (m['worker_insurance_rate'] ?? 0.07).toDouble(),
        employerInsuranceRate: (m['employer_insurance_rate'] ?? 0.23).toDouble(),
        applyTax: (m['apply_tax'] ?? 1) == 1,
        taxFreeMonthly: (m['tax_free_monthly'] ?? 400000000).toDouble(),
        supplementaryInsurance: (m['supplementary_insurance'] ?? 0).toDouble(),
        savingsFund: (m['savings_fund'] ?? 0).toDouble(),
        bonCardAdvanceDeduction: (m['bon_card_advance_deduction'] ?? 0).toDouble(),
        prevMonthRounding: (m['prev_month_rounding'] ?? 0).toDouble(),
        otherDeductions: (m['other_deductions'] ?? 0).toDouble(),
        roundNetPayUp: (m['round_net_pay_up'] ?? 1) == 1,
        annualLeaveQuotaMinutes: (m['annual_leave_quota_minutes'] ?? 11440) as int,
        leaveBalanceAdjustmentMinutes: (m['leave_balance_adjustment_minutes'] ?? 0) as int,
        showInToman: (m['show_in_toman'] ?? 0) == 1,
      );
}

enum ShiftKind { morning, afternoon, night, fixed, rest, custom }

extension ShiftKindX on ShiftKind {
  String get label {
    switch (this) {
      case ShiftKind.morning:
        return 'شیفت صبح';
      case ShiftKind.afternoon:
        return 'شیفت عصر';
      case ShiftKind.night:
        return 'شیفت شب';
      case ShiftKind.fixed:
        return 'شیفت ثابت';
      case ShiftKind.rest:
        return 'استراحت';
      case ShiftKind.custom:
        return 'سفارشی';
    }
  }
}

enum DayStatus {
  present,
  rest,
  friday,
  officialHoliday,
  paidLeave,
  unpaidLeave,
  sickLeave,
  excusedAbsence,
  unexcusedAbsence,
  mission,
  companyClosed,
  custom,
}

extension DayStatusX on DayStatus {
  String get label {
    switch (this) {
      case DayStatus.present:
        return 'حضور';
      case DayStatus.rest:
        return 'استراحت';
      case DayStatus.friday:
        return 'جمعه';
      case DayStatus.officialHoliday:
        return 'تعطیل رسمی';
      case DayStatus.paidLeave:
        return 'مرخصی با حقوق';
      case DayStatus.unpaidLeave:
        return 'مرخصی بدون حقوق';
      case DayStatus.sickLeave:
        return 'استعلاجی';
      case DayStatus.excusedAbsence:
        return 'غیبت موجه';
      case DayStatus.unexcusedAbsence:
        return 'غیبت غیرموجه';
      case DayStatus.mission:
        return 'مأموریت';
      case DayStatus.companyClosed:
        return 'تعطیلی شرکت';
      case DayStatus.custom:
        return 'سفارشی';
    }
  }
}

/// الگوی چرخه شیفت کاری (پیش‌فرض: ۷ روز صبح ۰۵-۱۷، ۱ استراحت، ۷ روز شب ۱۷-۰۵، ۱ استراحت)
class ShiftPattern {
  final int? id;
  final int profileId;
  final String name;
  final int startYear;
  final int startMonth;
  final int startDay;
  final int morningDays;
  final int morningStartHour;
  final int morningStartMinute;
  final int morningEndHour;
  final int morningEndMinute;
  final int afternoonDays;
  final int afternoonStartHour;
  final int afternoonStartMinute;
  final int afternoonEndHour;
  final int afternoonEndMinute;
  final int nightDays;
  final int nightStartHour;
  final int nightStartMinute;
  final int nightEndHour;
  final int nightEndMinute;
  final int restAfterMorning;
  final int restAfterNight;
  final int defaultBreakMinutes;
  final bool isActive;

  const ShiftPattern({
    this.id,
    required this.profileId,
    this.name = 'الگوی پیش‌فرض ۷-۱-۷-۱',
    this.startYear = 1405,
    this.startMonth = 1,
    this.startDay = 1,
    this.morningDays = 7,
    this.morningStartHour = 5,
    this.morningStartMinute = 0,
    this.morningEndHour = 17,
    this.morningEndMinute = 0,
    this.afternoonDays = 0,
    this.afternoonStartHour = 14,
    this.afternoonStartMinute = 0,
    this.afternoonEndHour = 22,
    this.afternoonEndMinute = 0,
    this.nightDays = 7,
    this.nightStartHour = 17,
    this.nightStartMinute = 0,
    this.nightEndHour = 5,
    this.nightEndMinute = 0,
    this.restAfterMorning = 1,
    this.restAfterNight = 1,
    this.defaultBreakMinutes = 60,
    this.isActive = true,
  });

  int get cycleLength =>
      morningDays + restAfterMorning + afternoonDays + nightDays + restAfterNight;

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'profile_id': profileId,
        'name': name,
        'start_year': startYear,
        'start_month': startMonth,
        'start_day': startDay,
        'morning_days': morningDays,
        'morning_start_h': morningStartHour,
        'morning_start_m': morningStartMinute,
        'morning_end_h': morningEndHour,
        'morning_end_m': morningEndMinute,
        'afternoon_days': afternoonDays,
        'afternoon_start_h': afternoonStartHour,
        'afternoon_start_m': afternoonStartMinute,
        'afternoon_end_h': afternoonEndHour,
        'afternoon_end_m': afternoonEndMinute,
        'night_days': nightDays,
        'night_start_h': nightStartHour,
        'night_start_m': nightStartMinute,
        'night_end_h': nightEndHour,
        'night_end_m': nightEndMinute,
        'rest_after_morning': restAfterMorning,
        'rest_after_night': restAfterNight,
        'default_break_minutes': defaultBreakMinutes,
        'is_active': isActive ? 1 : 0,
      };

  factory ShiftPattern.fromMap(Map<String, dynamic> m) => ShiftPattern(
        id: m['id'] as int?,
        profileId: (m['profile_id'] ?? 1) as int,
        name: (m['name'] ?? 'الگوی شیفت') as String,
        startYear: (m['start_year'] ?? 1405) as int,
        startMonth: (m['start_month'] ?? 1) as int,
        startDay: (m['start_day'] ?? 1) as int,
        morningDays: (m['morning_days'] ?? 7) as int,
        morningStartHour: (m['morning_start_h'] ?? 5) as int,
        morningStartMinute: (m['morning_start_m'] ?? 0) as int,
        morningEndHour: (m['morning_end_h'] ?? 17) as int,
        morningEndMinute: (m['morning_end_m'] ?? 0) as int,
        afternoonDays: (m['afternoon_days'] ?? 0) as int,
        afternoonStartHour: (m['afternoon_start_h'] ?? 14) as int,
        afternoonStartMinute: (m['afternoon_start_m'] ?? 0) as int,
        afternoonEndHour: (m['afternoon_end_h'] ?? 22) as int,
        afternoonEndMinute: (m['afternoon_end_m'] ?? 0) as int,
        nightDays: (m['night_days'] ?? 7) as int,
        nightStartHour: (m['night_start_h'] ?? 17) as int,
        nightStartMinute: (m['night_start_m'] ?? 0) as int,
        nightEndHour: (m['night_end_h'] ?? 5) as int,
        nightEndMinute: (m['night_end_m'] ?? 0) as int,
        restAfterMorning: (m['rest_after_morning'] ?? 1) as int,
        restAfterNight: (m['rest_after_night'] ?? 1) as int,
        defaultBreakMinutes: (m['default_break_minutes'] ?? 60) as int,
        isActive: (m['is_active'] ?? 1) == 1,
      );
}

/// رکورد ورود و خروج روزانه (پشتیبانی از چند بازه در یک روز و اصلاح دستی)
class WorkEntry {
  final int? id;
  final int profileId;
  final int year;
  final int month;
  final int day;
  final int checkInHour;
  final int checkInMinute;
  final int checkOutHour;
  final int checkOutMinute;
  final int breakMinutes;
  final ShiftKind shiftKind;
  final DayStatus status;
  final String note;
  final bool isManualOverride;
  final int? manualWorkedMinutes;
  final int? manualOvertimeMinutes;
  final int? manualNightMinutes;
  final int? manualFridayMinutes;
  final int? manualHolidayMinutes;
  final double? manualPayOverride;
  final String overrideReason;
  final String updatedAt;

  const WorkEntry({
    this.id,
    required this.profileId,
    required this.year,
    required this.month,
    required this.day,
    required this.checkInHour,
    required this.checkInMinute,
    required this.checkOutHour,
    required this.checkOutMinute,
    this.breakMinutes = 60,
    this.shiftKind = ShiftKind.morning,
    this.status = DayStatus.present,
    this.note = '',
    this.isManualOverride = false,
    this.manualWorkedMinutes,
    this.manualOvertimeMinutes,
    this.manualNightMinutes,
    this.manualFridayMinutes,
    this.manualHolidayMinutes,
    this.manualPayOverride,
    this.overrideReason = '',
    required this.updatedAt,
  });

  JalaliDate get jalali => JalaliDate(year, month, day);

  int get grossMinutes {
    if (status == DayStatus.rest ||
        status == DayStatus.paidLeave ||
        status == DayStatus.unpaidLeave ||
        status == DayStatus.sickLeave ||
        status == DayStatus.excusedAbsence ||
        status == DayStatus.unexcusedAbsence ||
        status == DayStatus.companyClosed) {
      return 0;
    }
    final start = checkInHour * 60 + checkInMinute;
    var end = checkOutHour * 60 + checkOutMinute;
    if (end <= start) end += 24 * 60;
    return end - start;
  }

  int get netMinutes {
    if (manualWorkedMinutes != null && isManualOverride) return manualWorkedMinutes!;
    final g = grossMinutes;
    if (g == 0) return 0;
    final n = g - breakMinutes;
    return n < 0 ? 0 : n;
  }

  /// محاسبه دقیق دقایق شب‌کاری (بازه ۲۲:۰۰ تا ۰۶:۰۰ حتی با عبور از نیمه‌شب)
  int get nightMinutes {
    if (manualNightMinutes != null && isManualOverride) return manualNightMinutes!;
    final g = grossMinutes;
    if (g == 0) return 0;
    final start = checkInHour * 60 + checkInMinute;
    var end = checkOutHour * 60 + checkOutMinute;
    if (end <= start) end += 24 * 60;
    int overlap(int a1, int a2, int b1, int b2) {
      final s = a1 > b1 ? a1 : b1;
      final e = a2 < b2 ? a2 : b2;
      return e > s ? e - s : 0;
    }

    var total = overlap(start, end, 0, 360) +
        overlap(start, end, 1320, 1800) +
        overlap(start, end, 2760, 2880);
    if (breakMinutes > 0 && total > 0 && g > 0) {
      total = (total * (netMinutes / g)).round();
    }
    return total < 0 ? 0 : total;
  }

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'profile_id': profileId,
        'year': year,
        'month': month,
        'day': day,
        'check_in_h': checkInHour,
        'check_in_m': checkInMinute,
        'check_out_h': checkOutHour,
        'check_out_m': checkOutMinute,
        'break_minutes': breakMinutes,
        'shift_kind': shiftKind.name,
        'status': status.name,
        'note': note,
        'is_manual_override': isManualOverride ? 1 : 0,
        'manual_worked_minutes': manualWorkedMinutes,
        'manual_overtime_minutes': manualOvertimeMinutes,
        'manual_night_minutes': manualNightMinutes,
        'manual_friday_minutes': manualFridayMinutes,
        'manual_holiday_minutes': manualHolidayMinutes,
        'manual_pay_override': manualPayOverride,
        'override_reason': overrideReason,
        'updated_at': updatedAt,
      };

  factory WorkEntry.fromMap(Map<String, dynamic> m) => WorkEntry(
        id: m['id'] as int?,
        profileId: (m['profile_id'] ?? 1) as int,
        year: (m['year'] ?? 1405) as int,
        month: (m['month'] ?? 1) as int,
        day: (m['day'] ?? 1) as int,
        checkInHour: (m['check_in_h'] ?? 5) as int,
        checkInMinute: (m['check_in_m'] ?? 0) as int,
        checkOutHour: (m['check_out_h'] ?? 17) as int,
        checkOutMinute: (m['check_out_m'] ?? 0) as int,
        breakMinutes: (m['break_minutes'] ?? 60) as int,
        shiftKind: ShiftKind.values.firstWhere((e) => e.name == m['shift_kind'], orElse: () => ShiftKind.morning),
        status: DayStatus.values.firstWhere((e) => e.name == m['status'], orElse: () => DayStatus.present),
        note: (m['note'] ?? '') as String,
        isManualOverride: (m['is_manual_override'] ?? 0) == 1,
        manualWorkedMinutes: m['manual_worked_minutes'] as int?,
        manualOvertimeMinutes: m['manual_overtime_minutes'] as int?,
        manualNightMinutes: m['manual_night_minutes'] as int?,
        manualFridayMinutes: m['manual_friday_minutes'] as int?,
        manualHolidayMinutes: m['manual_holiday_minutes'] as int?,
        manualPayOverride: (m['manual_pay_override'] as num?)?.toDouble(),
        overrideReason: (m['override_reason'] ?? '') as String,
        updatedAt: (m['updated_at'] ?? '') as String,
      );
}

/// رکورد مرخصی (ساعتی یا روزانه)
class LeaveRecord {
  final int? id;
  final int profileId;
  final int year;
  final int month;
  final int day;
  final bool isHourly;
  final int startHour;
  final int startMinute;
  final int endHour;
  final int endMinute;
  final int durationMinutes;
  final String leaveType; // استحقاقی / بدون حقوق / استعلاجی
  final bool isPaid;
  final String note;

  const LeaveRecord({
    this.id,
    required this.profileId,
    required this.year,
    required this.month,
    required this.day,
    this.isHourly = false,
    this.startHour = 8,
    this.startMinute = 0,
    this.endHour = 12,
    this.endMinute = 0,
    required this.durationMinutes,
    this.leaveType = 'استحقاقی',
    this.isPaid = true,
    this.note = '',
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'profile_id': profileId,
        'year': year,
        'month': month,
        'day': day,
        'is_hourly': isHourly ? 1 : 0,
        'start_h': startHour,
        'start_m': startMinute,
        'end_h': endHour,
        'end_m': endMinute,
        'duration_minutes': durationMinutes,
        'leave_type': leaveType,
        'is_paid': isPaid ? 1 : 0,
        'note': note,
      };

  factory LeaveRecord.fromMap(Map<String, dynamic> m) => LeaveRecord(
        id: m['id'] as int?,
        profileId: (m['profile_id'] ?? 1) as int,
        year: (m['year'] ?? 1405) as int,
        month: (m['month'] ?? 1) as int,
        day: (m['day'] ?? 1) as int,
        isHourly: (m['is_hourly'] ?? 0) == 1,
        startHour: (m['start_h'] ?? 8) as int,
        startMinute: (m['start_m'] ?? 0) as int,
        endHour: (m['end_h'] ?? 12) as int,
        endMinute: (m['end_m'] ?? 0) as int,
        durationMinutes: (m['duration_minutes'] ?? 440) as int,
        leaveType: (m['leave_type'] ?? 'استحقاقی') as String,
        isPaid: (m['is_paid'] ?? 1) == 1,
        note: (m['note'] ?? '') as String,
      );
}

/// رکورد مأموریت کاری با تفکیک هزینه‌ها از حقوق پایه
class MissionRecord {
  final int? id;
  final int profileId;
  final int year;
  final int month;
  final int day;
  final String destination;
  final int durationMinutes;
  final double transportCost;
  final double foodCost;
  final double lodgingCost;
  final double otherCost;
  final String status; // در انتظار / تأیید شده / پرداخت شده
  final String note;

  const MissionRecord({
    this.id,
    required this.profileId,
    required this.year,
    required this.month,
    required this.day,
    required this.destination,
    this.durationMinutes = 480,
    this.transportCost = 0,
    this.foodCost = 0,
    this.lodgingCost = 0,
    this.otherCost = 0,
    this.status = 'تأیید شده',
    this.note = '',
  });

  double get totalCost => transportCost + foodCost + lodgingCost + otherCost;

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'profile_id': profileId,
        'year': year,
        'month': month,
        'day': day,
        'destination': destination,
        'duration_minutes': durationMinutes,
        'transport_cost': transportCost,
        'food_cost': foodCost,
        'lodging_cost': lodgingCost,
        'other_cost': otherCost,
        'status': status,
        'note': note,
      };

  factory MissionRecord.fromMap(Map<String, dynamic> m) => MissionRecord(
        id: m['id'] as int?,
        profileId: (m['profile_id'] ?? 1) as int,
        year: (m['year'] ?? 1405) as int,
        month: (m['month'] ?? 1) as int,
        day: (m['day'] ?? 1) as int,
        destination: (m['destination'] ?? '') as String,
        durationMinutes: (m['duration_minutes'] ?? 480) as int,
        transportCost: (m['transport_cost'] ?? 0).toDouble(),
        foodCost: (m['food_cost'] ?? 0).toDouble(),
        lodgingCost: (m['lodging_cost'] ?? 0).toDouble(),
        otherCost: (m['other_cost'] ?? 0).toDouble(),
        status: (m['status'] ?? 'تأیید شده') as String,
        note: (m['note'] ?? '') as String,
      );
}

/// وام یا مساعده (کسر خودکار در بخش کسورات فیش حقوقی)
class LoanRecord {
  final int? id;
  final int profileId;
  final String title;
  final String loanType; // وام قرض‌الحسنه شرکت / مساعده / سایر
  final double totalAmount;
  final double monthlyInstallment;
  final int totalInstallments;
  final int paidInstallments;
  final int startYear;
  final int startMonth;
  final bool isActive;
  final String note;

  const LoanRecord({
    this.id,
    required this.profileId,
    required this.title,
    this.loanType = 'وام قرض‌الحسنه شرکت',
    required this.totalAmount,
    required this.monthlyInstallment,
    required this.totalInstallments,
    this.paidInstallments = 0,
    required this.startYear,
    required this.startMonth,
    this.isActive = true,
    this.note = '',
  });

  int get startYm => startYear * 12 + (startMonth - 1);
  int get endYm => startYm + totalInstallments - 1;

  double get remainingAmount {
    final rem = totalAmount - (paidInstallments * monthlyInstallment);
    return rem < 0 ? 0 : rem;
  }

  double get progress =>
      totalInstallments <= 0 ? 1.0 : (paidInstallments / totalInstallments).clamp(0.0, 1.0);

  bool get isCompleted => paidInstallments >= totalInstallments || remainingAmount <= 0;

  double installmentForMonth(int year, int month) {
    if (!isActive || isCompleted) return 0;
    final ym = year * 12 + (month - 1);
    return (ym >= startYm && ym <= endYm) ? monthlyInstallment : 0;
  }

  LoanRecord copyWith({
    String? title,
    String? loanType,
    double? totalAmount,
    double? monthlyInstallment,
    int? totalInstallments,
    int? paidInstallments,
    int? startYear,
    int? startMonth,
    bool? isActive,
    String? note,
  }) =>
      LoanRecord(
        id: id,
        profileId: profileId,
        title: title ?? this.title,
        loanType: loanType ?? this.loanType,
        totalAmount: totalAmount ?? this.totalAmount,
        monthlyInstallment: monthlyInstallment ?? this.monthlyInstallment,
        totalInstallments: totalInstallments ?? this.totalInstallments,
        paidInstallments: paidInstallments ?? this.paidInstallments,
        startYear: startYear ?? this.startYear,
        startMonth: startMonth ?? this.startMonth,
        isActive: isActive ?? this.isActive,
        note: note ?? this.note,
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'profile_id': profileId,
        'title': title,
        'loan_type': loanType,
        'total_amount': totalAmount,
        'monthly_installment': monthlyInstallment,
        'total_installments': totalInstallments,
        'paid_installments': paidInstallments,
        'start_year': startYear,
        'start_month': startMonth,
        'is_active': isActive ? 1 : 0,
        'note': note,
      };

  factory LoanRecord.fromMap(Map<String, dynamic> m) => LoanRecord(
        id: m['id'] as int?,
        profileId: (m['profile_id'] ?? 1) as int,
        title: (m['title'] ?? 'وام') as String,
        loanType: (m['loan_type'] ?? 'وام قرض‌الحسنه شرکت') as String,
        totalAmount: (m['total_amount'] ?? 0).toDouble(),
        monthlyInstallment: (m['monthly_installment'] ?? 0).toDouble(),
        totalInstallments: (m['total_installments'] ?? 1) as int,
        paidInstallments: (m['paid_installments'] ?? 0) as int,
        startYear: (m['start_year'] ?? 1405) as int,
        startMonth: (m['start_month'] ?? 1) as int,
        isActive: (m['is_active'] ?? 1) == 1,
        note: (m['note'] ?? '') as String,
      );
}

/// تعطیلات اختصاصی شرکت یا تعطیلات افزوده‌شده توسط کاربر
class CustomHoliday {
  final int? id;
  final int profileId;
  final int year;
  final int month;
  final int day;
  final String title;

  const CustomHoliday({
    this.id,
    required this.profileId,
    required this.year,
    required this.month,
    required this.day,
    required this.title,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'profile_id': profileId,
        'year': year,
        'month': month,
        'day': day,
        'title': title,
      };

  factory CustomHoliday.fromMap(Map<String, dynamic> m) => CustomHoliday(
        id: m['id'] as int?,
        profileId: (m['profile_id'] ?? 1) as int,
        year: (m['year'] ?? 1405) as int,
        month: (m['month'] ?? 1) as int,
        day: (m['day'] ?? 1) as int,
        title: (m['title'] ?? 'تعطیلی شرکت') as String,
      );
}

/// لاگ تاریخچه تغییرات (Audit Log)
class AuditLogEntry {
  final int? id;
  final int profileId;
  final String section;
  final String action;
  final String oldValue;
  final String newValue;
  final String reason;
  final String actor;
  final String createdAt;

  const AuditLogEntry({
    this.id,
    required this.profileId,
    required this.section,
    required this.action,
    this.oldValue = '',
    this.newValue = '',
    this.reason = '',
    this.actor = 'کاربر',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'profile_id': profileId,
        'section': section,
        'action': action,
        'old_value': oldValue,
        'new_value': newValue,
        'reason': reason,
        'actor': actor,
        'created_at': createdAt,
      };

  factory AuditLogEntry.fromMap(Map<String, dynamic> m) => AuditLogEntry(
        id: m['id'] as int?,
        profileId: (m['profile_id'] ?? 1) as int,
        section: (m['section'] ?? '') as String,
        action: (m['action'] ?? '') as String,
        oldValue: (m['old_value'] ?? '') as String,
        newValue: (m['new_value'] ?? '') as String,
        reason: (m['reason'] ?? '') as String,
        actor: (m['actor'] ?? 'کاربر') as String,
        createdAt: (m['created_at'] ?? '') as String,
      );
}
