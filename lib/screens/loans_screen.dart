import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/jalali.dart';
import '../widgets/common_widgets.dart';

class LoansScreen extends StatelessWidget {
  final int profileId;
  final int currentYear;
  final int currentMonth;
  final SalaryConfig config;
  final List<LoanRecord> loans;
  final ValueChanged<LoanRecord> onSaveLoan;
  final ValueChanged<int> onDeleteLoan;

  const LoansScreen({
    super.key,
    required this.profileId,
    required this.currentYear,
    required this.currentMonth,
    required this.config,
    required this.loans,
    required this.onSaveLoan,
    required this.onDeleteLoan,
  });

  void _openCreate(BuildContext context) {
    final titleCtrl = TextEditingController(text: 'وام قرض‌الحسنه شرکت');
    final totalCtrl = TextEditingController();
    final countCtrl = TextEditingController(text: '10');
    final instCtrl = TextEditingController();
    final paidCtrl = TextEditingController(text: '0');
    var loanType = 'وام قرض‌الحسنه شرکت';
    var startM = currentMonth;
    var startY = currentYear;

    void recalc() {
      final t = FaFormat.parseNum(totalCtrl.text);
      final c = FaFormat.parseInt(countCtrl.text);
      if (t > 0 && c > 0) instCtrl.text = (t / c).round().toString();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 18, right: 18, top: 16),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('افزودن وام / مساعده به کسورات', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: loanType,
                  decoration: const InputDecoration(labelText: 'نوع'),
                  items: ['وام قرض‌الحسنه شرکت', 'مساعده', 'صندوق شرکت', 'سایر']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setS(() => loanType = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'عنوان')),
                const SizedBox(height: 10),
                TextField(controller: totalCtrl, keyboardType: TextInputType.number, onChanged: (_) => recalc(), decoration: const InputDecoration(labelText: 'مبلغ کل (ریال)')),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: TextField(controller: countCtrl, keyboardType: TextInputType.number, onChanged: (_) => recalc(), decoration: const InputDecoration(labelText: 'تعداد اقساط'))),
                  const SizedBox(width: 8),
                  Expanded(child: TextField(controller: instCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'قسط ماهانه (ریال)'))),
                ]),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(child: TextField(controller: paidCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'اقساط پرداخت‌شده'))),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<int>(
                      value: startM,
                      decoration: const InputDecoration(labelText: 'ماه شروع'),
                      items: List.generate(12, (i) => DropdownMenuItem(value: i + 1, child: Text(JalaliDate.monthNames[i]))),
                      onChanged: (v) {
                        if (v != null) setS(() => startM = v);
                      },
                    ),
                  ),
                ]),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () {
                    final total = FaFormat.parseNum(totalCtrl.text);
                    final inst = FaFormat.parseNum(instCtrl.text);
                    if (total <= 0 || inst <= 0) return;
                    onSaveLoan(LoanRecord(
                      profileId: profileId,
                      title: titleCtrl.text.trim(),
                      loanType: loanType,
                      totalAmount: total,
                      monthlyInstallment: inst,
                      totalInstallments: FaFormat.parseInt(countCtrl.text, fallback: 1),
                      paidInstallments: FaFormat.parseInt(paidCtrl.text),
                      startYear: startY,
                      startMonth: startM,
                    ));
                    Navigator.pop(ctx);
                  },
                  style: FilledButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 14)),
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('ثبت در کسورات'),
                ),
                const SizedBox(height: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unit = config.showInToman ? CurrencyUnit.toman : CurrencyUnit.rial;
    final remTotal = loans.fold<double>(0, (s, l) => s + l.remainingAmount);
    final activeInst = loans.fold<double>(0, (s, l) => s + l.installmentForMonth(currentYear, currentMonth));

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 92),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('وام و مساعده (کسورات)', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
            FilledButton.tonalIcon(onPressed: () => _openCreate(context), icon: const Icon(Icons.add), label: const Text('وام جدید')),
          ],
        ),
        const SizedBox(height: 10),
        AppCard(
          gradient: const LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: [Color(0xFF2B1D24), AppColors.navy]),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('کل مانده بدهی', style: TextStyle(color: Colors.white70, fontSize: 11)),
                Text(FaFormat.money(remTotal, unit: unit), style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
              ]),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                const Text('کسر از این ماه', style: TextStyle(color: Colors.white70, fontSize: 11)),
                Text(FaFormat.money(activeInst, unit: unit), style: const TextStyle(color: Color(0xFFFDE68A), fontSize: 15, fontWeight: FontWeight.w800)),
              ]),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (loans.isEmpty)
          const AppCard(child: Padding(padding: EdgeInsets.all(24), child: Center(child: Text('هنوز وامی ثبت نشده است'))))
        else
          ...loans.map((l) => AppCard(
                margin: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(child: Text('${l.title} (${l.loanType})', style: const TextStyle(fontWeight: FontWeight.w800))),
                      Switch(value: l.isActive, onChanged: (v) => onSaveLoan(l.copyWith(isActive: v))),
                      IconButton(icon: const Icon(Icons.delete_outline, color: AppColors.danger), onPressed: () => l.id != null ? onDeleteLoan(l.id!) : null),
                    ]),
                    Text('قسط ماهانه: ${FaFormat.money(l.monthlyInstallment, unit: unit)} | مانده: ${FaFormat.money(l.remainingAmount, unit: unit)}', style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(value: l.progress, minHeight: 8, borderRadius: BorderRadius.circular(8)),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${FaFormat.toPersianDigits('${l.paidInstallments}')} از ${FaFormat.toPersianDigits('${l.totalInstallments}')} قسط', style: const TextStyle(fontSize: 11)),
                        if (!l.isCompleted)
                          TextButton.icon(
                            onPressed: () => onSaveLoan(l.copyWith(paidInstallments: l.paidInstallments + 1)),
                            icon: const Icon(Icons.check_circle_outline, size: 16),
                            label: const Text('پرداخت یک قسط'),
                          ),
                      ],
                    ),
                  ],
                ),
              )),
      ],
    );
  }
}
