import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../models/models.dart';
import '../services/backup_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/common_widgets.dart';
import 'profile_setup_screen.dart';

class AdminPanelScreen extends StatefulWidget {
  final WorkProfile profile;
  final VoidCallback onChanged;
  const AdminPanelScreen({super.key, required this.profile, required this.onChanged});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {
  SalaryConfig? _config;
  ShiftPattern? _pattern;
  List<AuditLogEntry> _logs = [];
  List<CustomHoliday> _holidays = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final pid = widget.profile.id!;
    final c = await AppDatabase.instance.getSalaryConfig(pid);
    final p = await AppDatabase.instance.getActiveShiftPattern(pid);
    final l = await AppDatabase.instance.getAuditLogs(pid);
    final h = await AppDatabase.instance.getCustomHolidays(pid);
    if (!mounted) return;
    setState(() {
      _config = c;
      _pattern = p;
      _logs = l;
      _holidays = h;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_config == null || _pattern == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('پنل مدیریت'),
          actions: [
            IconButton(
              tooltip: 'ایجاد پروفایل جدید',
              icon: const Icon(Icons.person_add_alt_1_rounded),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => ProfileSetupScreen(
                  onCreated: (_) {
                    Navigator.of(context).pop();
                    widget.onChanged();
                  },
                ),
              )),
            ),
          ],
          bottom: const TabBar(isScrollable: true, tabs: [
            Tab(text: 'حقوق و کسورات'),
            Tab(text: 'چرخه شیفت'),
            Tab(text: 'تعطیلات'),
            Tab(text: 'بکاپ و تاریخچه'),
          ]),
        ),
        body: TabBarView(children: [
          _buildSalaryTab(),
          _buildShiftTab(),
          _buildHolidaysTab(),
          _buildBackupAuditTab(),
        ]),
      ),
    );
  }

  Widget _buildSalaryTab() {
    final c = _config!;
    final baseCtrl = TextEditingController(text: c.baseMonthlySalary.round().toString());
    final senCtrl = TextEditingController(text: c.seniorityMonthly.round().toString());
    final jobCtrl = TextEditingController(text: c.jobBonus.round().toString());
    final supCtrl = TextEditingController(text: c.supervisionBonus.round().toString());
    final mgmtCtrl = TextEditingController(text: c.managementBonus.round().toString());
    final mBonusCtrl = TextEditingController(text: c.monthlyBonus.round().toString());
    final houseCtrl = TextEditingController(text: c.housingAllowance.round().toString());
    final grocCtrl = TextEditingController(text: c.groceryAllowance.round().toString());
    final bonCardCtrl = TextEditingController(text: c.bonCardAllowance.round().toString());
    final suppInsCtrl = TextEditingController(text: c.supplementaryInsurance.round().toString());
    final fundCtrl = TextEditingController(text: c.savingsFund.round().toString());
    final bonAdvCtrl = TextEditingController(text: c.bonCardAdvanceDeduction.round().toString());
    final prevRoundCtrl = TextEditingController(text: c.prevMonthRounding.round().toString());

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(spacing: 8, children: [
          ActionChip(
            label: const Text('بارگذاری نمونه ۱۴۰۴'),
            onPressed: () async {
              final sample = SalaryConfig.sample1404(c.profileId);
              await AppDatabase.instance.saveSalaryConfig(sample, reason: 'بارگذاری نمونه ۱۴۰۴');
              await _load();
              widget.onChanged();
            },
          ),
          ActionChip(
            label: const Text('پیش‌فرض ۱۴۰۵'),
            onPressed: () async {
              final def = SalaryConfig(profileId: c.profileId, legalYear: 1405);
              await AppDatabase.instance.saveSalaryConfig(def, reason: 'بارگذاری پیش‌فرض ۱۴۰۵');
              await _load();
              widget.onChanged();
            },
          ),
        ]),
        const SizedBox(height: 10),
        _numField('حقوق پایه ماهانه (ریال)', baseCtrl),
        _numField('پایه سنوات (ریال)', senCtrl),
        _numField('فوق‌العاده شغل (ریال)', jobCtrl),
        _numField('حق سرپرستی / سرکارگری (ریال)', supCtrl),
        _numField('پاداش مدیریت (ریال)', mgmtCtrl),
        _numField('پاداش ماهانه (ریال)', mBonusCtrl),
        _numField('حق مسکن (ریال)', houseCtrl),
        _numField('بن کارگری (ریال)', grocCtrl),
        _numField('بن کارت (اضافات - ریال)', bonCardCtrl),
        const Divider(),
        const Text('کسورات ثابت ماهانه', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.danger)),
        const SizedBox(height: 8),
        _numField('بیمه تکمیلی (ریال)', suppInsCtrl),
        _numField('صندوق قرض‌الحسنه شرکت (ریال)', fundCtrl),
        _numField('مساعده بن کارت (ریال)', bonAdvCtrl),
        _numField('کسر روندینگ ماه قبل (ریال)', prevRoundCtrl),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () async {
            final updated = c.copyWith(
              baseMonthlySalary: FaFormat.parseNum(baseCtrl.text),
              seniorityMonthly: FaFormat.parseNum(senCtrl.text),
              jobBonus: FaFormat.parseNum(jobCtrl.text),
              supervisionBonus: FaFormat.parseNum(supCtrl.text),
              managementBonus: FaFormat.parseNum(mgmtCtrl.text),
              monthlyBonus: FaFormat.parseNum(mBonusCtrl.text),
              housingAllowance: FaFormat.parseNum(houseCtrl.text),
              groceryAllowance: FaFormat.parseNum(grocCtrl.text),
              bonCardAllowance: FaFormat.parseNum(bonCardCtrl.text),
              supplementaryInsurance: FaFormat.parseNum(suppInsCtrl.text),
              savingsFund: FaFormat.parseNum(fundCtrl.text),
              bonCardAdvanceDeduction: FaFormat.parseNum(bonAdvCtrl.text),
              prevMonthRounding: FaFormat.parseNum(prevRoundCtrl.text),
            );
            await AppDatabase.instance.saveSalaryConfig(updated);
            await _load();
            widget.onChanged();
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تنظیمات حقوق ذخیره شد')));
          },
          icon: const Icon(Icons.save_rounded),
          label: const Text('ذخیره تنظیمات حقوق'),
        ),
      ],
    );
  }

  Widget _buildShiftTab() {
    final p = _pattern!;
    final mDays = TextEditingController(text: p.morningDays.toString());
    final rMorn = TextEditingController(text: p.restAfterMorning.toString());
    final nDays = TextEditingController(text: p.nightDays.toString());
    final rNight = TextEditingController(text: p.restAfterNight.toString());
    final brk = TextEditingController(text: p.defaultBreakMinutes.toString());
    final sy = TextEditingController(text: p.startYear.toString());
    final sm = TextEditingController(text: p.startMonth.toString());
    final sd = TextEditingController(text: p.startDay.toString());

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const AppCard(
          child: Text('الگوی پیش‌فرض: ۷ روز شیفت صبح (۰۵ تا ۱۷) ← ۱ روز استراحت ← ۷ روز شیفت شب (۱۷ تا ۰۵) ← ۱ روز استراحت (تکرار چرخه ۱۶ روزه)'),
        ),
        const SizedBox(height: 12),
        _numField('تعداد روزهای شیفت صبح', mDays),
        _numField('تعداد روز استراحت بعد از صبح', rMorn),
        _numField('تعداد روزهای شیفت شب', nDays),
        _numField('تعداد روز استراحت بعد از شب', rNight),
        const Text('مدت استراحت / تایم ناهار داخل شیفت:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        const SizedBox(height: 6),
        StatefulBuilder(
          builder: (ctx, setB) => Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [0, 30, 45, 60, 90, 120].map((m) {
              final cur = FaFormat.parseInt(brk.text, fallback: 60);
              return ChoiceChip(
                label: Text(m == 0 ? 'ندارد' : '${FaFormat.toPersianDigits('$m')} دقیقه'),
                selected: cur == m,
                onSelected: (_) {
                  brk.text = m.toString();
                  setB(() {});
                },
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 8),
        _numField('مقدار دلخواه استراحت / ناهار (دقیقه)', brk),
        Row(children: [
          Expanded(child: _numField('سال شروع', sy)),
          const SizedBox(width: 6),
          Expanded(child: _numField('ماه شروع', sm)),
          const SizedBox(width: 6),
          Expanded(child: _numField('روز شروع', sd)),
        ]),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () async {
            final updated = ShiftPattern(
              id: p.id,
              profileId: p.profileId,
              name: p.name,
              startYear: FaFormat.parseInt(sy.text, fallback: 1405),
              startMonth: FaFormat.parseInt(sm.text, fallback: 1),
              startDay: FaFormat.parseInt(sd.text, fallback: 1),
              morningDays: FaFormat.parseInt(mDays.text, fallback: 7),
              restAfterMorning: FaFormat.parseInt(rMorn.text, fallback: 1),
              nightDays: FaFormat.parseInt(nDays.text, fallback: 7),
              restAfterNight: FaFormat.parseInt(rNight.text, fallback: 1),
              defaultBreakMinutes: FaFormat.parseInt(brk.text, fallback: 60),
            );
            await AppDatabase.instance.saveShiftPattern(updated);
            await _load();
            widget.onChanged();
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('چرخه شیفت ذخیره شد')));
          },
          icon: const Icon(Icons.save_rounded),
          label: const Text('ذخیره چرخه شیفت'),
        ),
      ],
    );
  }

  Widget _buildHolidaysTab() {
    final yCtrl = TextEditingController(text: '1405');
    final mCtrl = TextEditingController(text: '1');
    final dCtrl = TextEditingController(text: '1');
    final tCtrl = TextEditingController();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppCard(
          child: Column(children: [
            Row(children: [
              Expanded(child: _numField('سال', yCtrl)),
              const SizedBox(width: 6),
              Expanded(child: _numField('ماه', mCtrl)),
              const SizedBox(width: 6),
              Expanded(child: _numField('روز', dCtrl)),
            ]),
            TextField(controller: tCtrl, decoration: const InputDecoration(labelText: 'عنوان تعطیلی شرکت')),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              onPressed: () async {
                if (tCtrl.text.trim().isEmpty) return;
                await AppDatabase.instance.addCustomHoliday(CustomHoliday(
                  profileId: widget.profile.id!,
                  year: FaFormat.parseInt(yCtrl.text, fallback: 1405),
                  month: FaFormat.parseInt(mCtrl.text, fallback: 1),
                  day: FaFormat.parseInt(dCtrl.text, fallback: 1),
                  title: tCtrl.text.trim(),
                ));
                await _load();
                widget.onChanged();
              },
              icon: const Icon(Icons.add),
              label: const Text('افزودن تعطیلی'),
            ),
          ]),
        ),
        const SizedBox(height: 10),
        ..._holidays.map((h) => ListTile(
              title: Text(h.title),
              subtitle: Text('${h.year}/${h.month}/${h.day}'),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                onPressed: () async {
                  await AppDatabase.instance.deleteCustomHoliday(h.id!);
                  await _load();
                  widget.onChanged();
                },
              ),
            )),
      ],
    );
  }

  Widget _buildBackupAuditTab() {
    final passCtrl = TextEditingController();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        AppCard(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Text('پشتیبان‌گیری رمزگذاری‌شده', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            TextField(controller: passCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'رمز فایل پشتیبان')),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () async {
                    if (passCtrl.text.trim().length < 4) return;
                    await BackupService.exportEncryptedBackup(passCtrl.text.trim());
                  },
                  icon: const Icon(Icons.backup_rounded),
                  label: const Text('ایجاد بکاپ'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    if (passCtrl.text.trim().length < 4) return;
                    try {
                      final ok = await BackupService.restoreEncryptedBackup(passCtrl.text.trim());
                      if (ok) {
                        widget.onChanged();
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('بازیابی انجام شد')));
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطا: $e')));
                    }
                  },
                  icon: const Icon(Icons.restore_rounded),
                  label: const Text('بازیابی'),
                ),
              ),
            ]),
          ]),
        ),
        const SizedBox(height: 14),
        const Text('تاریخچه تغییرات (Audit Log)', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        const SizedBox(height: 6),
        ..._logs.map((l) => ListTile(
              dense: true,
              title: Text('${l.section}: ${l.action}'),
              subtitle: Text('${l.newValue}${l.reason.isNotEmpty ? ' • علت: ${l.reason}' : ''}'),
              trailing: Text(l.actor, style: const TextStyle(fontSize: 11)),
            )),
      ],
    );
  }

  Widget _numField(String label, TextEditingController ctrl) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(controller: ctrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: label)),
      );
}
