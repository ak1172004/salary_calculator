import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/app_database.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/jalali.dart';
import '../widgets/entry_sheet.dart';
import 'admin_gate_screen.dart';
import 'attendance_screen.dart';
import 'dashboard_screen.dart';
import 'leave_mission_screen.dart';
import 'loans_screen.dart';
import 'payslip_screen.dart';
import 'profile_setup_screen.dart';

class HomeShell extends StatefulWidget {
  final VoidCallback onToggleTheme;
  const HomeShell({super.key, required this.onToggleTheme});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  bool _loading = true;
  int _tab = 0;
  late int _year;
  late int _month;

  List<WorkProfile> _profiles = [];
  WorkProfile? _activeProfile;
  SalaryConfig? _config;
  ShiftPattern? _pattern;
  List<WorkEntry> _entries = [];
  List<LeaveRecord> _leaves = [];
  List<MissionRecord> _missions = [];
  List<LoanRecord> _loans = [];
  List<CustomHoliday> _holidays = [];

  @override
  void initState() {
    super.initState();
    final now = JalaliDate.now();
    _year = now.year;
    _month = now.month;
    _reload();
  }

  Future<void> _reload({int? selectProfileId}) async {
    final prefs = await SharedPreferences.getInstance();
    final profiles = await AppDatabase.instance.getProfiles();
    if (profiles.isEmpty) {
      if (!mounted) return;
      setState(() {
        _profiles = [];
        _activeProfile = null;
        _loading = false;
      });
      return;
    }
    final savedId = selectProfileId ?? _activeProfile?.id ?? prefs.getInt('mozdyar_active_profile_id');
    final active = savedId != null
        ? profiles.firstWhere((p) => p.id == savedId, orElse: () => profiles.first)
        : profiles.first;
    final pid = active.id!;
    await prefs.setInt('mozdyar_active_profile_id', pid);
    final cfg = await AppDatabase.instance.getSalaryConfig(pid);
    final pat = await AppDatabase.instance.getActiveShiftPattern(pid);
    final ent = await AppDatabase.instance.getEntries(pid);
    final lv = await AppDatabase.instance.getLeaves(pid);
    final ms = await AppDatabase.instance.getMissions(pid);
    final ln = await AppDatabase.instance.getLoans(pid);
    final hl = await AppDatabase.instance.getCustomHolidays(pid);
    if (!mounted) return;
    setState(() {
      _profiles = profiles;
      _activeProfile = active;
      _config = cfg;
      _pattern = pat;
      _entries = ent;
      _leaves = lv;
      _missions = ms;
      _loans = ln;
      _holidays = hl;
      _loading = false;
    });
  }

  void _prevMonth() => setState(() {
        if (_month == 1) {
          _month = 12;
          _year--;
        } else {
          _month--;
        }
      });

  void _nextMonth() => setState(() {
        if (_month == 12) {
          _month = 1;
          _year++;
        } else {
          _month++;
        }
      });

  void _openEntry({int? day, WorkEntry? existing}) {
    final d = day ?? JalaliDate.now().day;
    final prev = _entries.where((e) => e.year == _year && e.month == _month && e.day == d - 1).toList();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => EntrySheet(
        profileId: _activeProfile!.id!,
        year: _year,
        month: _month,
        day: d,
        config: _config!,
        pattern: _pattern!,
        holidays: _holidays,
        existing: existing,
        previousDayEntry: prev.isNotEmpty ? prev.first : null,
        onSave: (entry) async {
          final sameDay = _entries
              .where((e) =>
                  e.year == entry.year &&
                  e.month == entry.month &&
                  e.day == entry.day &&
                  e.id != entry.id)
              .toList();
          if (sameDay.isNotEmpty) {
            final prev = sameDay.first;
            final action = await showDialog<String>(
              context: context,
              builder: (c) => AlertDialog(
                title: const Text('تردد تکراری در این روز'),
                content: Text(
                  'برای روز ${entry.year}/${entry.month}/${entry.day} قبلاً یک تردد ثبت شده است '
                  '(ساعت ${prev.checkInHour.toString().padLeft(2, '0')}:${prev.checkInMinute.toString().padLeft(2, '0')} '
                  'تا ${prev.checkOutHour.toString().padLeft(2, '0')}:${prev.checkOutMinute.toString().padLeft(2, '0')}).\n'
                  'چه کاری انجام شود؟',
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(c, 'cancel'), child: const Text('انصراف')),
                  TextButton(onPressed: () => Navigator.pop(c, 'replace'), child: const Text('جایگزینی با قبلی')),
                  FilledButton(onPressed: () => Navigator.pop(c, 'add'), child: const Text('ثبت بازه دوم')),
                ],
              ),
            );
            if (action == null || action == 'cancel') return;
            if (action == 'replace') {
              await AppDatabase.instance.deleteEntry(prev.id!, _activeProfile!.id!);
            }
          }
          await AppDatabase.instance.saveEntry(entry);
          await _reload();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_activeProfile == null) {
      return ProfileSetupScreen(onCreated: (id) => _reload(selectProfileId: id));
    }

    final tabs = [
      DashboardScreen(
        profile: _activeProfile!,
        config: _config!,
        pattern: _pattern!,
        year: _year,
        month: _month,
        entries: _entries,
        leaves: _leaves,
        missions: _missions,
        loans: _loans,
        holidays: _holidays,
        onPrevMonth: _prevMonth,
        onNextMonth: _nextMonth,
        onNavigate: (i) => setState(() => _tab = i),
      ),
      AttendanceScreen(
        year: _year,
        month: _month,
        config: _config!,
        pattern: _pattern!,
        entries: _entries,
        holidays: _holidays,
        onPrevMonth: _prevMonth,
        onNextMonth: _nextMonth,
        onTapDay: (d) => _openEntry(day: d),
        onEditEntry: (e) => _openEntry(existing: e),
        onDeleteEntry: (e) async {
          await AppDatabase.instance.deleteEntry(e.id!, _activeProfile!.id!);
          await _reload();
        },
      ),
      PayslipScreen(
        profile: _activeProfile!,
        year: _year,
        month: _month,
        config: _config!,
        pattern: _pattern!,
        entries: _entries,
        leaves: _leaves,
        missions: _missions,
        loans: _loans,
        holidays: _holidays,
        onPrevMonth: _prevMonth,
        onNextMonth: _nextMonth,
      ),
      LoansScreen(
        profileId: _activeProfile!.id!,
        currentYear: _year,
        currentMonth: _month,
        config: _config!,
        loans: _loans,
        onSaveLoan: (l) async {
          await AppDatabase.instance.saveLoan(l);
          await _reload();
        },
        onDeleteLoan: (id) async {
          await AppDatabase.instance.deleteLoan(id);
          await _reload();
        },
      ),
      LeaveMissionScreen(
        profileId: _activeProfile!.id!,
        currentYear: _year,
        currentMonth: _month,
        config: _config!,
        leaves: _leaves,
        missions: _missions,
        onSaveLeave: (l) async {
          await AppDatabase.instance.saveLeave(l);
          await _reload();
        },
        onDeleteLeave: (id) async {
          await AppDatabase.instance.deleteLeave(id);
          await _reload();
        },
        onSaveMission: (m) async {
          await AppDatabase.instance.saveMission(m);
          await _reload();
        },
        onDeleteMission: (id) async {
          await AppDatabase.instance.deleteMission(id);
          await _reload();
        },
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: PopupMenuButton<int>(
          tooltip: 'انتخاب یا ایجاد پروفایل',
          onSelected: (val) {
            if (val == -1) {
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => ProfileSetupScreen(
                  onCreated: (id) async {
                    Navigator.of(context).pop();
                    await _reload(selectProfileId: id);
                  },
                ),
              ));
            } else {
              _reload(selectProfileId: val);
            }
          },
          itemBuilder: (_) => [
            ..._profiles.map(
              (p) => PopupMenuItem<int>(
                value: p.id!,
                child: Row(
                  children: [
                    Icon(
                      p.id == _activeProfile!.id ? Icons.check_circle_rounded : Icons.business_center_outlined,
                      size: 18,
                      color: p.id == _activeProfile!.id ? AppColors.primary : null,
                    ),
                    const SizedBox(width: 8),
                    Text(p.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem<int>(
              value: -1,
              child: Row(
                children: [
                  Icon(Icons.add_circle_outline_rounded, size: 18, color: AppColors.primary),
                  SizedBox(width: 8),
                  Text('ایجاد پروفایل جدید', style: TextStyle(fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ],
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_activeProfile!.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
              const SizedBox(width: 4),
              const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final next = _config!.copyWith(showInToman: !_config!.showInToman);
              await AppDatabase.instance.saveSalaryConfig(next, actor: 'کاربر', reason: 'تغییر واحد پول');
              await _reload();
            },
            child: Text(_config!.showInToman ? 'تومان' : 'ریال', style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
          IconButton(icon: const Icon(Icons.brightness_6_rounded), onPressed: widget.onToggleTheme, tooltip: 'تغییر تم'),
          IconButton(
            icon: const Icon(Icons.admin_panel_settings_rounded),
            tooltip: 'پنل مدیریت رمزدار',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => AdminGateScreen(profile: _activeProfile!, onChanged: () => _reload()),
            )),
          ),
        ],
      ),
      body: tabs[_tab],
      floatingActionButton: (_tab == 0 || _tab == 1)
          ? FloatingActionButton.extended(
              onPressed: () => _openEntry(),
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.navy,
              icon: const Icon(Icons.add_rounded),
              label: const Text('ثبت کارکرد', style: TextStyle(fontWeight: FontWeight.w800)),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'داشبورد'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), label: 'تردد'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'فیش حقوق'),
          NavigationDestination(icon: Icon(Icons.account_balance_outlined), label: 'وام'),
          NavigationDestination(icon: Icon(Icons.flight_takeoff_outlined), label: 'مرخصی/مأموریت'),
        ],
      ),
    );
  }
}
