import 'package:flutter/material.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';

class LeaveMissionScreen extends StatelessWidget {
  final int profileId;
  final int currentYear;
  final int currentMonth;
  final SalaryConfig config;
  final List<LeaveRecord> leaves;
  final List<MissionRecord> missions;
  final ValueChanged<LeaveRecord> onSaveLeave;
  final ValueChanged<int> onDeleteLeave;
  final ValueChanged<MissionRecord> onSaveMission;
  final ValueChanged<int> onDeleteMission;

  const LeaveMissionScreen({
    super.key,
    required this.profileId,
    required this.currentYear,
    required this.currentMonth,
    required this.config,
    required this.leaves,
    required this.missions,
    required this.onSaveLeave,
    required this.onDeleteLeave,
    required this.onSaveMission,
    required this.onDeleteMission,
  });

  void _addLeaveDialog(BuildContext context) {
    final dayCtrl = TextEditingController(text: '1');
    final durCtrl = TextEditingController(text: '440');
    final noteCtrl = TextEditingController();
    var isHourly = false;
    var type = 'استحقاقی';
    var isPaid = true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('ثبت مرخصی'),
          content: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButtonFormField<String>(
                value: type,
                decoration: const InputDecoration(labelText: 'نوع مرخصی'),
                items: ['استحقاقی', 'بدون حقوق', 'استعلاجی'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) {
                  if (v != null) {
                    setS(() {
                      type = v;
                      isPaid = v != 'بدون حقوق';
                    });
                  }
                },
              ),
              SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('مرخصی ساعتی'), value: isHourly, onChanged: (v) => setS(() { isHourly = v; durCtrl.text = v ? '120' : '440'; })),
              TextField(controller: dayCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'روز ماه')),
              const SizedBox(height: 8),
              TextField(controller: durCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'مدت (دقیقه)')),
              const SizedBox(height: 8),
              TextField(controller: noteCtrl, decoration: const InputDecoration(labelText: 'توضیحات')),
            ]),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('انصراف')),
            FilledButton(
              onPressed: () {
                onSaveLeave(LeaveRecord(
                  profileId: profileId,
                  year: currentYear,
                  month: currentMonth,
                  day: FaFormat.parseInt(dayCtrl.text, fallback: 1),
                  isHourly: isHourly,
                  durationMinutes: FaFormat.parseInt(durCtrl.text, fallback: 440),
                  leaveType: type,
                  isPaid: isPaid,
                  note: noteCtrl.text.trim(),
                ));
                Navigator.pop(ctx);
              },
              child: const Text('ذخیره'),
            ),
          ],
        ),
      ),
    );
  }

  void _addMissionDialog(BuildContext context) {
    final destCtrl = TextEditingController();
    final dayCtrl = TextEditingController(text: '1');
    final transCtrl = TextEditingController(text: '0');
    final foodCtrl = TextEditingController(text: '0');
    final lodgeCtrl = TextEditingController(text: '0');
    final otherCtrl = TextEditingController(text: '0');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ثبت مأموریت'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextField(controller: destCtrl, decoration: const InputDecoration(labelText: 'مقصد مأموریت')),
            const SizedBox(height: 8),
            TextField(controller: dayCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'روز ماه')),
            const SizedBox(height: 8),
            TextField(controller: transCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'هزینه رفت‌وآمد (ریال)')),
            const SizedBox(height: 8),
            TextField(controller: foodCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'هزینه غذا (ریال)')),
            const SizedBox(height: 8),
            TextField(controller: lodgeCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'هزینه اقامت (ریال)')),
            const SizedBox(height: 8),
            TextField(controller: otherCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'سایر هزینه‌ها (ریال)')),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('انصراف')),
          FilledButton(
            onPressed: () {
              if (destCtrl.text.trim().isEmpty) return;
              onSaveMission(MissionRecord(
                profileId: profileId,
                year: currentYear,
                month: currentMonth,
                day: FaFormat.parseInt(dayCtrl.text, fallback: 1),
                destination: destCtrl.text.trim(),
                transportCost: FaFormat.parseNum(transCtrl.text),
                foodCost: FaFormat.parseNum(foodCtrl.text),
                lodgingCost: FaFormat.parseNum(lodgeCtrl.text),
                otherCost: FaFormat.parseNum(otherCtrl.text),
              ));
              Navigator.pop(ctx);
            },
            child: const Text('ذخیره'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unit = config.showInToman ? CurrencyUnit.toman : CurrencyUnit.rial;
    final usedPaidMins = leaves.where((l) => l.isPaid).fold<int>(0, (s, l) => s + l.durationMinutes);
    final balanceMins = config.annualLeaveQuotaMinutes + config.leaveBalanceAdjustmentMinutes - usedPaidMins;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 92),
      children: [
        const Text('مرخصی و مأموریت', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        AppCard(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('مانده مرخصی سالانه', style: TextStyle(fontSize: 12)),
                Text(FaFormat.minutesToHm(balanceMins), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.primary)),
              ]),
              FilledButton.tonalIcon(onPressed: () => _addLeaveDialog(context), icon: const Icon(Icons.add), label: const Text('مرخصی جدید')),
            ],
          ),
        ),
        const SizedBox(height: 8),
        ...leaves.map((l) => AppCard(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${l.leaveType} (${l.isHourly ? 'ساعتی' : 'روزانه'}) • ${l.year}/${l.month}/${l.day}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    Text('مدت: ${FaFormat.minutesToHm(l.durationMinutes)} | ${l.isPaid ? 'با حقوق' : 'بدون حقوق'}', style: const TextStyle(fontSize: 11)),
                  ]),
                ),
                IconButton(icon: const Icon(Icons.delete_outline, color: AppColors.danger), onPressed: () => l.id != null ? onDeleteLeave(l.id!) : null),
              ]),
            )),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('مأموریت‌های کاری', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            FilledButton.tonalIcon(onPressed: () => _addMissionDialog(context), icon: const Icon(Icons.add), label: const Text('مأموریت جدید')),
          ],
        ),
        const SizedBox(height: 8),
        ...missions.map((m) => AppCard(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              child: Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('${m.destination} • ${m.year}/${m.month}/${m.day}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    Text('هزینه کل (جدا از حقوق): ${FaFormat.money(m.totalCost, unit: unit)}', style: const TextStyle(fontSize: 11, color: AppColors.secondary)),
                  ]),
                ),
                IconButton(icon: const Icon(Icons.delete_outline, color: AppColors.danger), onPressed: () => m.id != null ? onDeleteMission(m.id!) : null),
              ]),
            )),
      ],
    );
  }
}
