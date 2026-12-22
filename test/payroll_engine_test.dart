import 'package:flutter_test/flutter_test.dart';
import 'package:salary_calculator/models/models.dart';
import 'package:salary_calculator/services/payroll_engine.dart';
import 'package:salary_calculator/services/shift_scheduler.dart';
import 'package:salary_calculator/utils/jalali.dart';

void main() {
  test('Night shift crossing midnight (17:00 to 05:00 with 1h break) equals 11h net', () {
    final e = WorkEntry(
      profileId: 1,
      year: 1405,
      month: 1,
      day: 10,
      checkInHour: 17,
      checkInMinute: 0,
      checkOutHour: 5,
      checkOutMinute: 0,
      breakMinutes: 60,
      shiftKind: ShiftKind.night,
      status: DayStatus.present,
      updatedAt: '',
    );
    expect(e.grossMinutes, 720);
    expect(e.netMinutes, 660);
    expect(e.nightMinutes > 0, true);
  });

  test('Default 7-1-7-1 rotating shift cycle repeats every 16 days', () {
    const p = ShiftPattern(profileId: 1, startYear: 1405, startMonth: 1, startDay: 1);
    expect(p.cycleLength, 16);
    expect(ShiftScheduler.forDate(const JalaliDate(1405, 1, 1), p).kind, ShiftKind.morning);
    expect(ShiftScheduler.forDate(const JalaliDate(1405, 1, 7), p).kind, ShiftKind.morning);
    expect(ShiftScheduler.forDate(const JalaliDate(1405, 1, 8), p).kind, ShiftKind.rest);
    expect(ShiftScheduler.forDate(const JalaliDate(1405, 1, 9), p).kind, ShiftKind.night);
    expect(ShiftScheduler.forDate(const JalaliDate(1405, 1, 15), p).kind, ShiftKind.night);
    expect(ShiftScheduler.forDate(const JalaliDate(1405, 1, 16), p).kind, ShiftKind.rest);
    expect(ShiftScheduler.forDate(const JalaliDate(1405, 1, 17), p).kind, ShiftKind.morning);
  });

  test('Matches sample 1404 Dey payslip formulas and loan deduction', () {
    final cfg = SalaryConfig.sample1404(1);
    final pat = ShiftPattern(profileId: 1);
    final loan = LoanRecord(
      id: 1,
      profileId: 1,
      title: 'وام قرض‌الحسنه شرکت',
      totalAmount: 150000000,
      monthlyInstallment: 25000000,
      totalInstallments: 6,
      paidInstallments: 1,
      startYear: 1404,
      startMonth: 8,
    );

    final res = PayrollEngine.calculateMonthly(
      year: 1404,
      month: 10,
      config: cfg,
      pattern: pat,
      entries: [],
      leaves: [],
      missions: [],
      loans: [loan],
      customHolidays: [],
      overrideRegularOtMinutes: 54 * 60 + 35,
      overrideHolidayOtMinutes: 68 * 60 + 23,
    );

    expect(res.shiftAllowancePay.round(), 43164806);
    expect(res.regularOvertimePay.round(), 66636578);
    expect(res.holidayOvertimePay.round(), 83483932);
    expect(res.socialSecurityInsurance.round(), 31905934);
    expect(res.loanDeduction.round(), 25000000);
  });
}
