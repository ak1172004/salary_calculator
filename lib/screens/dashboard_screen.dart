import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/payroll_engine.dart';
import '../services/shift_scheduler.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/jalali.dart';
import '../widgets/common_widgets.dart';

class DashboardScreen extends StatelessWidget {
  final WorkProfile profile;
  final SalaryConfig config;
  final ShiftPattern pattern;
  final int year;
  final int month;
  final List<WorkEntry> entries;
  final List<LeaveRecord> leaves;
  final List<MissionRecord> missions;
  final List<LoanRecord> loans;
  final List<CustomHoliday> holidays;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<int> onNavigate;

  const DashboardScreen({
    super.key,
    required this.profile,
    required this.config,
    required this.pattern,
    required this.year,
    required this.month,
    required this.entries,
    required this.leaves,
    required this.missions,
    required this.loans,
    required this.holidays,
    required this.onPrevMonth,
    required this.onNextMonth,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final p = PayrollEngine.calculateMonthly(
      year: year,
      month: month,
      config: config,
      pattern: pattern,
      entries: entries,
      leaves: leaves,
      missions: missions,
      loans: loans,
      customHolidays: holidays,
    );
    final unit = config.showInToman ? CurrencyUnit.toman : CurrencyUnit.rial;
    final today = JalaliDate.now();
    final todayShift = ShiftScheduler.forDate(today, pattern);
    final monthName = JalaliDate.monthNames[month - 1];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 92),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(profile.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
              Text('قانون کار ${FaFormat.toPersianDigits('${config.legalYear}')} • ${today.formatShort()}', style: const TextStyle(fontSize: 11)),
            ]),
            Row(children: [
              IconButton(onPressed: onPrevMonth, icon: const Icon(Icons.chevron_right_rounded)),
              Text('$monthName ${FaFormat.toPersianDigits('$year')}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              IconButton(onPressed: onNextMonth, icon: const Icon(Icons.chevron_left_rounded)),
            ]),
          ],
        ),
        const SizedBox(height: 10),

        // کارت خالص دریافتی
        AppCard(
          gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [AppColors.navy, AppColors.navyElevated]),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('خالص دریافتی تخمینی این ماه', style: TextStyle(color: Colors.white70, fontSize: 13)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: Colors.white.withAlpha(35), borderRadius: BorderRadius.circular(18)),
                    child: Text(
                      todayShift.isRest
                          ? 'امروز: استراحت'
                          : 'امروز: ${todayShift.kind.label} (${FaFormat.time(todayShift.startHour, todayShift.startMinute)}-${FaFormat.time(todayShift.endHour, todayShift.endMinute)})',
                      style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(FaFormat.money(p.netPay, unit: unit), style: const TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('اضافات: ${FaFormat.money(p.grossAdditions, unit: unit, withUnit: false)}', style: const TextStyle(color: Colors.white, fontSize: 11.5)),
                  Text('کسورات: ${FaFormat.money(p.totalDeductions, unit: unit, withUnit: false)}', style: const TextStyle(color: Color(0xFFFECDD3), fontSize: 11.5)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // گرید KPI
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 1.75,
          children: [
            _kpi('ساعات کارکرد', FaFormat.minutesToHm(p.totalWorkedMinutes), 'موظفی: ${FaFormat.minutesToHm(p.totalRequiredMinutes)}', AppColors.primary, () => onNavigate(1)),
            _kpi('اضافه‌کاری عادی', FaFormat.minutesToHm(p.regularOvertimeMinutes), FaFormat.money(p.regularOvertimePay, unit: unit, withUnit: false), AppColors.accent, () => onNavigate(2)),
            _kpi('تعطیل / جمعه‌کاری', FaFormat.minutesToHm(p.holidayOvertimeMinutes), FaFormat.money(p.holidayOvertimePay, unit: unit, withUnit: false), AppColors.purple, () => onNavigate(2)),
            _kpi('اقساط وام (کسورات)', FaFormat.money(p.loanDeduction, unit: unit, withUnit: false), '${FaFormat.toPersianDigits('${p.activeLoans.length}')} وام فعال', AppColors.danger, () => onNavigate(3)),
            _kpi('حضور / غیبت / مرخصی', '${FaFormat.toPersianDigits('${p.presentDays}')} / ${FaFormat.toPersianDigits('${p.absenceDays}')} / ${FaFormat.toPersianDigits('${p.leaveDays}')}', 'روزهای ثبت‌شده', AppColors.secondary, () => onNavigate(4)),
            _kpi('هزینه مأموریت (جدا)', FaFormat.money(p.missionTotalCost, unit: unit, withUnit: false), '${FaFormat.toPersianDigits('${p.missionDays}')} مأموریت', AppColors.primaryDark, () => onNavigate(4)),
          ],
        ),
        const SizedBox(height: 14),

        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('تفکیک حقوق و کسورات', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              Center(
                child: DonutChart(
                  centerTitle: FaFormat.money(p.grossAdditions, unit: unit, withUnit: false),
                  centerSubtitle: unit == CurrencyUnit.toman ? 'جمع اضافات (تومان)' : 'جمع اضافات (ریال)',
                  slices: [
                    DonutSlice('پایه', p.baseSalary, AppColors.primary),
                    DonutSlice('مزایا و سنوات', p.housingAllowance + p.groceryAllowance + p.childAllowance + p.seniorityMonthly + p.marriageAllowance, AppColors.secondary),
                    DonutSlice('اضافه‌کار و نوبت', p.regularOvertimePay + p.holidayOvertimePay + p.shiftAllowancePay, AppColors.accent),
                    DonutSlice('بیمه و مالیات', p.socialSecurityInsurance + p.incomeTax, AppColors.purple),
                    DonutSlice('وام و سایر کسورات', p.loanDeduction + p.bonCardAdvanceDeduction + p.savingsFund + p.supplementaryInsurance, AppColors.danger),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _kpi(String title, String value, String sub, Color color, VoidCallback onTap) {
    return AppCard(
      padding: const EdgeInsets.all(12),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(title, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900), overflow: TextOverflow.ellipsis),
          const SizedBox(height: 2),
          Text(sub, style: const TextStyle(fontSize: 10), overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
