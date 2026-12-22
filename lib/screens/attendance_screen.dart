import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/payroll_engine.dart';
import '../services/shift_scheduler.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/jalali.dart';
import '../widgets/common_widgets.dart';

class AttendanceScreen extends StatelessWidget {
  final int year;
  final int month;
  final SalaryConfig config;
  final ShiftPattern pattern;
  final List<WorkEntry> entries;
  final List<CustomHoliday> holidays;
  final VoidCallback onPrevMonth;
  final VoidCallback onNextMonth;
  final ValueChanged<int> onTapDay;
  final ValueChanged<WorkEntry> onEditEntry;
  final ValueChanged<WorkEntry> onDeleteEntry;

  const AttendanceScreen({
    super.key,
    required this.year,
    required this.month,
    required this.config,
    required this.pattern,
    required this.entries,
    required this.holidays,
    required this.onPrevMonth,
    required this.onNextMonth,
    required this.onTapDay,
    required this.onEditEntry,
    required this.onDeleteEntry,
  });

  @override
  Widget build(BuildContext context) {
    final daysInMonth = JalaliDate.monthLength(year, month);
    final monthEntries = entries.where((e) => e.year == year && e.month == month).toList()
      ..sort((a, b) => b.day.compareTo(a.day));
    final monthName = JalaliDate.monthNames[month - 1];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 92),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('تقویم و تردد', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            Row(children: [
              IconButton(onPressed: onPrevMonth, icon: const Icon(Icons.chevron_right_rounded)),
              Text('$monthName ${FaFormat.toPersianDigits('$year')}', style: const TextStyle(fontWeight: FontWeight.w700)),
              IconButton(onPressed: onNextMonth, icon: const Icon(Icons.chevron_left_rounded)),
            ]),
          ],
        ),
        const SizedBox(height: 8),
        // تقویم ماهانه شمسی با نمایش خودکار شیفت چرخشی، جمعه و تعطیلات رسمی
        AppCard(
          padding: const EdgeInsets.all(10),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              childAspectRatio: 0.92,
            ),
            itemCount: daysInMonth,
            itemBuilder: (ctx, idx) {
              final d = idx + 1;
              final jd = JalaliDate(year, month, d);
              final today = JalaliDate.now();
              final isToday = jd.year == today.year && jd.month == today.month && jd.day == today.day;
              final isFri = jd.isFriday;
              final isHol = jd.isOfficialHoliday || PayrollEngine.isCustomHoliday(jd, holidays);
              final planned = ShiftScheduler.forDate(jd, pattern);
              final hasEntry = monthEntries.any((e) => e.day == d);

              Color bg;
              if (isToday) {
                bg = const Color(0xFF10B981).withAlpha(95);
              } else if (hasEntry) {
                bg = AppColors.primary.withAlpha(55);
              } else if (isHol) {
                bg = AppColors.danger.withAlpha(42);
              } else if (isFri) {
                bg = AppColors.purple.withAlpha(38);
              } else if (planned.isRest) {
                bg = Colors.grey.withAlpha(35);
              } else {
                bg = planned.kind == ShiftKind.night
                    ? AppColors.secondary.withAlpha(28)
                    : AppColors.accent.withAlpha(24);
              }

              final shortTag = isToday
                  ? 'امروز'
                  : (hasEntry
                      ? 'ثبت'
                      : (isHol ? 'تعطیل' : (planned.isRest ? 'استراحت' : (planned.kind == ShiftKind.night ? 'شب' : 'صبح'))));

              return InkWell(
                onTap: () => onTapDay(d),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isToday
                          ? const Color(0xFF34D399)
                          : (hasEntry ? AppColors.primary : Colors.transparent),
                      width: isToday ? 2.0 : 1.0,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        FaFormat.toPersianDigits('$d'),
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                          color: isToday ? Colors.white : (isHol || isFri ? AppColors.danger : null),
                        ),
                      ),
                      Text(
                        shortTag,
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                          color: isToday ? Colors.white : null,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        if (monthEntries.isEmpty)
          const AppCard(
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text('روی هر روز تقویم بزن یا دکمه + رو فشار بده تا تردد ثبت بشه'),
              ),
            ),
          )
        else
          ...monthEntries.map((e) {
            final bd = PayrollEngine.analyzeDay(entry: e, config: config, pattern: pattern, customHolidays: holidays);
            return AppCard(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              onTap: () => onEditEntry(e),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.primary.withAlpha(40),
                    child: Text(FaFormat.toPersianDigits('${e.day}'), style: const TextStyle(fontWeight: FontWeight.w900)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${e.jalali.formatFull()} • ${e.shiftKind.label}', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                      Text(
                        '${FaFormat.time(e.checkInHour, e.checkInMinute)} تا ${FaFormat.time(e.checkOutHour, e.checkOutMinute)} | مفید: ${FaFormat.minutesToHm(bd.workedMinutes)}${e.isManualOverride ? ' (دستی)' : ''}',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ]),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: AppColors.danger, size: 20),
                    onPressed: () async {
                      final ok = await showDialog<bool>(
                        context: context,
                        builder: (c) => AlertDialog(
                          title: const Text('حذف رکورد'),
                          content: const Text('آیا از حذف این تردد مطمئن هستید؟'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('انصراف')),
                            FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('حذف')),
                          ],
                        ),
                      );
                      if (ok == true) onDeleteEntry(e);
                    },
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}
