import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/models.dart';
import '../services/export_service.dart';
import '../services/payroll_engine.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/jalali.dart';
import '../widgets/common_widgets.dart';

class PayslipScreen extends StatelessWidget {
  final WorkProfile profile;
  final int year;
  final int month;
  final SalaryConfig config;
  final ShiftPattern pattern;
  final List<WorkEntry> entries;
  final List<LeaveRecord> leaves;
  final List<MissionRecord> missions;
  final List<LoanRecord> loans;
  final List<CustomHoliday> holidays;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;

  const PayslipScreen({
    super.key,
    required this.profile,
    required this.year,
    required this.month,
    required this.config,
    required this.pattern,
    required this.entries,
    required this.leaves,
    required this.missions,
    required this.loans,
    required this.holidays,
    required this.onPrevMonth,
    required this.onNextMonth,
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
    String m(num v) => FaFormat.money(v, unit: unit);
    final monthName = JalaliDate.monthNames[month - 1];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 92),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('فیش حقوقی', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            Row(children: [
              IconButton(onPressed: onPrevMonth, icon: const Icon(Icons.chevron_right_rounded)),
              Text('$monthName ${FaFormat.toPersianDigits('$year')}', style: const TextStyle(fontWeight: FontWeight.w700)),
              IconButton(onPressed: onNextMonth, icon: const Icon(Icons.chevron_left_rounded)),
            ]),
          ],
        ),
        const SizedBox(height: 10),
        AppCard(
          gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [AppColors.navy, AppColors.navyElevated]),
          child: Column(
            children: [
              Text('${profile.name} ${profile.personnelCode.isNotEmpty ? '(${profile.personnelCode})' : ''}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
              const SizedBox(height: 4),
              Text(m(p.netPay), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              const Text('خالص دریافتی قابل پرداخت', style: TextStyle(color: Colors.white70, fontSize: 11)),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // دکمه‌های خروجی PDF / Excel / CSV / فرمول‌ها
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.tonalIcon(
              onPressed: () => ExportService.exportPdf(profile: profile, payroll: p, entries: entries.where((e) => e.year == year && e.month == month).toList()),
              icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
              label: const Text('خروجی PDF'),
            ),
            FilledButton.tonalIcon(
              onPressed: () => ExportService.exportExcel(
                profile: profile,
                payroll: p,
                entries: entries.where((e) => e.year == year && e.month == month).toList(),
                leaves: leaves.where((e) => e.year == year && e.month == month).toList(),
                missions: missions.where((e) => e.year == year && e.month == month).toList(),
              ),
              icon: const Icon(Icons.table_chart_rounded, size: 18),
              label: const Text('خروجی Excel'),
            ),
            OutlinedButton.icon(
              onPressed: () => ExportService.exportCsv(payroll: p, entries: entries.where((e) => e.year == year && e.month == month).toList()),
              icon: const Icon(Icons.description_outlined, size: 18),
              label: const Text('CSV'),
            ),
            OutlinedButton.icon(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  builder: (c) => ListView(
                    padding: const EdgeInsets.all(18),
                    children: [
                      const Text('فرمول و جزئیات محاسبات', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                      const Divider(),
                      ...p.formulas.map((f) => ListTile(
                            dense: true,
                            title: Text(f.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                            subtitle: Text(f.formula, style: const TextStyle(fontSize: 11)),
                            trailing: Text(m(f.amount), style: TextStyle(color: f.isDeduction ? AppColors.danger : AppColors.primary, fontWeight: FontWeight.w800, fontSize: 11)),
                          )),
                    ],
                  ),
                );
              },
              icon: const Icon(Icons.functions_rounded, size: 18),
              label: const Text('فرمول‌ها'),
            ),
          ],
        ),
        const SizedBox(height: 12),

        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('لیست پرداختی‌ها (اضافات)', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppColors.primary)),
              const Divider(),
              MoneyRow('حقوق پایه', m(p.baseSalary)),
              MoneyRow('حق مسکن', m(p.housingAllowance)),
              MoneyRow('بن کارگری', m(p.groceryAllowance)),
              if (p.childAllowance > 0) MoneyRow('حق اولاد', m(p.childAllowance)),
              if (p.managementBonus > 0) MoneyRow('پاداش مدیریت', m(p.managementBonus)),
              if (p.jobBonus > 0) MoneyRow('فوق‌العاده شغل', m(p.jobBonus)),
              if (p.marriageAllowance > 0) MoneyRow('حق تأهل', m(p.marriageAllowance)),
              if (p.bonCardAllowance > 0) MoneyRow('بن کارت', m(p.bonCardAllowance)),
              if (p.monthlyBonus > 0) MoneyRow('پاداش ماهانه', m(p.monthlyBonus)),
              if (p.supervisionBonus > 0) MoneyRow('حق سرپرستی / سرکارگری', m(p.supervisionBonus)),
              if (p.seniorityMonthly > 0) MoneyRow('پایه سنوات', m(p.seniorityMonthly)),
              if (p.otherFixedAllowances > 0) MoneyRow('سایر مزایای ثابت', m(p.otherFixedAllowances)),
              if (p.otherVariableAllowances > 0) MoneyRow('سایر مزایای متغیر', m(p.otherVariableAllowances)),
              MoneyRow('اضافه‌کار عادی (${FaFormat.minutesToHm(p.regularOvertimeMinutes)})', m(p.regularOvertimePay), color: AppColors.accent),
              MoneyRow('اضافه‌کار تعطیلی / جمعه (${FaFormat.minutesToHm(p.holidayOvertimeMinutes)})', m(p.holidayOvertimePay), color: AppColors.purple),
              if (p.shiftAllowancePay > 0) MoneyRow('نوبت‌کاری (${FaFormat.toPersianDigits('${(config.shiftAllowanceRate * 100).toStringAsFixed(1)}')}٪)', m(p.shiftAllowancePay)),
              if (p.nightBonusPay > 0) MoneyRow('فوق‌العاده شب‌کاری', m(p.nightBonusPay)),
              if (p.roundingUp > 0) MoneyRow('روند به بالای خالص دریافتی', m(p.roundingUp)),
              const Divider(),
              MoneyRow('مجموع اضافات', m(p.grossAdditions), bold: true, color: AppColors.primary),
            ],
          ),
        ),
        const SizedBox(height: 12),

        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('لیست کسورات (شامل وام و مساعده)', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppColors.danger)),
              const Divider(),
              if (p.prevMonthRounding > 0) MoneyRow('کسر روندینگ ماه قبل', m(p.prevMonthRounding)),
              if (p.supplementaryInsurance > 0) MoneyRow('بیمه تکمیلی', m(p.supplementaryInsurance)),
              if (p.savingsFund > 0) MoneyRow('صندوق قرض‌الحسنه شرکت', m(p.savingsFund)),
              if (p.bonCardAdvanceDeduction > 0) MoneyRow('مساعده بن کارت', m(p.bonCardAdvanceDeduction)),
              ...p.activeLoans.map(
                (l) => MoneyRow('وام: ${l.title} (مانده: ${FaFormat.money(l.remainingAmount, unit: unit, withUnit: false)})', m(l.monthlyInstallment), color: AppColors.danger),
              ),
              if (p.deficitDeduction > 0) MoneyRow('کسری کار (${FaFormat.minutesToHm(p.deficitMinutes)})', m(p.deficitDeduction)),
              if (p.unpaidLeaveDeduction > 0) MoneyRow('مرخصی بدون حقوق', m(p.unpaidLeaveDeduction)),
              MoneyRow('بیمه تأمین اجتماعی (۷٪)', m(p.socialSecurityInsurance)),
              MoneyRow('مالیات حقوق', m(p.incomeTax)),
              if (p.otherDeductions > 0) MoneyRow('سایر کسورات', m(p.otherDeductions)),
              const Divider(),
              MoneyRow('مجموع کسورات', m(p.totalDeductions), bold: true, color: AppColors.danger),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (p.missionTotalCost > 0)
          AppCard(
            child: MoneyRow('جمع هزینه مأموریت (جدا از حقوق پایه)', m(p.missionTotalCost), bold: true, color: AppColors.secondary),
          ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () {
            final text = 'فیش حقوق ${profile.name} — $monthName $year\nجمع اضافات: ${m(p.grossAdditions)}\nجمع کسورات: ${m(p.totalDeductions)}\nخالص دریافتی: ${m(p.netPay)}';
            Clipboard.setData(ClipboardData(text: text));
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('خلاصه فیش کپی شد')));
          },
          icon: const Icon(Icons.copy_rounded),
          label: const Text('کپی خلاصه فیش حقوقی'),
        ),
      ],
    );
  }
}
