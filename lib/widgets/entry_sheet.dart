import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/payroll_engine.dart';
import '../services/shift_scheduler.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/jalali.dart';

class EntrySheet extends StatefulWidget {
  final int profileId;
  final int year;
  final int month;
  final int day;
  final SalaryConfig config;
  final ShiftPattern pattern;
  final List<CustomHoliday> holidays;
  final WorkEntry? existing;
  final WorkEntry? previousDayEntry;
  final ValueChanged<WorkEntry> onSave;

  const EntrySheet({
    super.key,
    required this.profileId,
    required this.year,
    required this.month,
    required this.day,
    required this.config,
    required this.pattern,
    required this.holidays,
    this.existing,
    this.previousDayEntry,
    required this.onSave,
  });

  @override
  State<EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends State<EntrySheet> {
  late int _day;
  late TimeOfDay _inTime;
  late TimeOfDay _outTime;
  late int _breakMins;
  late ShiftKind _shiftKind;
  late DayStatus _status;
  late bool _isManual;
  late TextEditingController _noteCtrl;
  late TextEditingController _manualOtCtrl;
  late TextEditingController _reasonCtrl;

  @override
  void initState() {
    super.initState();
    _day = widget.existing?.day ?? widget.day;
    final planned = ShiftScheduler.forDate(JalaliDate(widget.year, widget.month, _day), widget.pattern);
    if (widget.existing != null) {
      final e = widget.existing!;
      _inTime = TimeOfDay(hour: e.checkInHour, minute: e.checkInMinute);
      _outTime = TimeOfDay(hour: e.checkOutHour, minute: e.checkOutMinute);
      _breakMins = e.breakMinutes;
      _shiftKind = e.shiftKind;
      _status = e.status;
      _isManual = e.isManualOverride;
      _noteCtrl = TextEditingController(text: e.note);
      _manualOtCtrl = TextEditingController(text: (e.manualOvertimeMinutes ?? 0).toString());
      _reasonCtrl = TextEditingController(text: e.overrideReason);
    } else {
      _shiftKind = planned.kind;
      _status = planned.isRest ? DayStatus.rest : DayStatus.present;
      _inTime = TimeOfDay(hour: planned.isRest ? 5 : planned.startHour, minute: planned.startMinute);
      _outTime = TimeOfDay(hour: planned.isRest ? 17 : planned.endHour, minute: planned.endMinute);
      _breakMins = planned.isRest ? 60 : planned.breakMinutes;
      _isManual = false;
      _noteCtrl = TextEditingController();
      _manualOtCtrl = TextEditingController(text: '0');
      _reasonCtrl = TextEditingController();
    }
  }

  WorkEntry _buildDraft() => WorkEntry(
        id: widget.existing?.id,
        profileId: widget.profileId,
        year: widget.year,
        month: widget.month,
        day: _day,
        checkInHour: _inTime.hour,
        checkInMinute: _inTime.minute,
        checkOutHour: _outTime.hour,
        checkOutMinute: _outTime.minute,
        breakMinutes: _breakMins,
        shiftKind: _shiftKind,
        status: _status,
        note: _noteCtrl.text.trim(),
        isManualOverride: _isManual,
        manualOvertimeMinutes: _isManual ? FaFormat.parseInt(_manualOtCtrl.text) : null,
        overrideReason: _isManual ? _reasonCtrl.text.trim() : '',
        updatedAt: DateTime.now().toIso8601String(),
      );

  Future<void> _pickTime(bool isIn) async {
    final p = await showTimePicker(
      context: context,
      initialTime: isIn ? _inTime : _outTime,
      builder: (c, child) => MediaQuery(data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
    if (p != null) setState(() => isIn ? _inTime = p : _outTime = p);
  }

  @override
  Widget build(BuildContext context) {
    final maxDays = JalaliDate.monthLength(widget.year, widget.month);
    final draft = _buildDraft();
    final bd = PayrollEngine.analyzeDay(
      entry: draft,
      config: widget.config,
      pattern: widget.pattern,
      customHolidays: widget.holidays,
    );
    final unit = widget.config.showInToman ? CurrencyUnit.toman : CurrencyUnit.rial;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 18, right: 18, top: 14),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(widget.existing == null ? 'ثبت کارکرد روزانه' : 'ویرایش کارکرد', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                if (widget.previousDayEntry != null && widget.existing == null)
                  TextButton.icon(
                    onPressed: () {
                      final p = widget.previousDayEntry!;
                      setState(() {
                        _inTime = TimeOfDay(hour: p.checkInHour, minute: p.checkInMinute);
                        _outTime = TimeOfDay(hour: p.checkOutHour, minute: p.checkOutMinute);
                        _breakMins = p.breakMinutes;
                        _shiftKind = p.shiftKind;
                        _status = p.status;
                      });
                    },
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    label: const Text('کپی روز قبل', style: TextStyle(fontSize: 11)),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _day.clamp(1, maxDays),
                    decoration: const InputDecoration(labelText: 'روز ماه'),
                    items: List.generate(maxDays, (i) {
                      final d = i + 1;
                      final jd = JalaliDate(widget.year, widget.month, d);
                      return DropdownMenuItem(value: d, child: Text('${FaFormat.toPersianDigits('$d')} ${jd.monthName} (${jd.weekDayName})'));
                    }),
                    onChanged: (v) {
                      if (v != null) setState(() => _day = v);
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<ShiftKind>(
                    value: _shiftKind,
                    decoration: const InputDecoration(labelText: 'نوع شیفت'),
                    items: ShiftKind.values.map((s) => DropdownMenuItem(value: s, child: Text(s.label))).toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _shiftKind = v);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<DayStatus>(
              value: _status,
              decoration: const InputDecoration(labelText: 'وضعیت روز'),
              items: DayStatus.values.map((s) => DropdownMenuItem(value: s, child: Text(s.label))).toList(),
              onChanged: (v) {
                if (v != null) setState(() => _status = v);
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickTime(true),
                    icon: const Icon(Icons.login_rounded, color: AppColors.primary),
                    label: Text('ورود: ${FaFormat.time(_inTime.hour, _inTime.minute)}'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickTime(false),
                    icon: const Icon(Icons.logout_rounded, color: AppColors.secondary),
                    label: Text('خروج: ${FaFormat.time(_outTime.hour, _outTime.minute)}'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              children: [0, 30, 45, 60, 90].map((m) => ChoiceChip(
                label: Text(m == 0 ? 'بدون استراحت' : 'استراحت ${FaFormat.toPersianDigits('$m')} د', style: const TextStyle(fontSize: 11)),
                selected: _breakMins == m,
                onSelected: (_) => setState(() => _breakMins = m),
              )).toList(),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(22),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.primary.withAlpha(70)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(children: [Text(FaFormat.minutesToHm(bd.workedMinutes), style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.primary)), const Text('کار مفید', style: TextStyle(fontSize: 10))]),
                  Column(children: [Text(FaFormat.minutesToHm(bd.regularOvertimeMinutes), style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.accent)), const Text('اضافه‌کار', style: TextStyle(fontSize: 10))]),
                  Column(children: [Text(FaFormat.minutesToHm(bd.holidayOrFridayMinutes), style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.purple)), const Text('تعطیل/جمعه', style: TextStyle(fontSize: 10))]),
                  Column(children: [Text(FaFormat.money(bd.estimatedDayPay, unit: unit, withUnit: false), style: const TextStyle(fontWeight: FontWeight.w900, color: AppColors.secondary, fontSize: 11)), const Text('اضافه مزد', style: TextStyle(fontSize: 10))]),
                ],
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('اصلاح دستی محاسبات این روز', style: TextStyle(fontSize: 13)),
              value: _isManual,
              onChanged: (v) => setState(() => _isManual = v),
            ),
            if (_isManual) ...[
              TextField(controller: _manualOtCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'دقیقه اضافه‌کاری دستی')),
              const SizedBox(height: 8),
              TextField(controller: _reasonCtrl, decoration: const InputDecoration(labelText: 'علت اصلاح دستی (ثبت در تاریخچه)')),
              const SizedBox(height: 8),
            ],
            TextField(controller: _noteCtrl, decoration: const InputDecoration(labelText: 'توضیحات')),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () {
                widget.onSave(_buildDraft());
                Navigator.of(context).pop();
              },
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 14)),
              icon: const Icon(Icons.check_rounded),
              label: const Text('ذخیره در دیتابیس', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 18),
          ],
        ),
      ),
    );
  }
}
