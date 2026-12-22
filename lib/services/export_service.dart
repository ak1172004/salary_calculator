import 'dart:convert';
import 'dart:io';
import 'package:excel/excel.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../models/models.dart';
import '../utils/formatters.dart';
import '../utils/jalali.dart';
import 'payroll_engine.dart';

class ExportService {
  static Future<void> exportExcel({
    required WorkProfile profile,
    required MonthlyPayrollResult payroll,
    required List<WorkEntry> entries,
    required List<LeaveRecord> leaves,
    required List<MissionRecord> missions,
  }) async {
    final excel = Excel.createExcel();
    final monthName = JalaliDate.monthNames[payroll.month - 1];

    // شیت ۱: فیش حقوقی
    final sPay = excel['Payslip'];
    excel.setDefaultSheet('Payslip');
    sPay.appendRow([TextCellValue('پروفایل'), TextCellValue(profile.name)]);
    sPay.appendRow([TextCellValue('شرکت'), TextCellValue(profile.companyName)]);
    sPay.appendRow([TextCellValue('شماره پرسنلی'), TextCellValue(profile.personnelCode)]);
    sPay.appendRow([TextCellValue('دوره'), TextCellValue('$monthName ${payroll.year}')]);
    sPay.appendRow([TextCellValue(''), TextCellValue('')]);
    sPay.appendRow([TextCellValue('شرح پرداختی (ریال)'), TextCellValue('مبلغ')]);

    void addRow(String k, double v) {
      sPay.appendRow([TextCellValue(k), DoubleCellValue(v.roundToDouble())]);
    }

    addRow('حقوق پایه', payroll.baseSalary);
    addRow('حق مسکن', payroll.housingAllowance);
    addRow('بن کارگری', payroll.groceryAllowance);
    addRow('حق اولاد', payroll.childAllowance);
    addRow('پاداش مدیریت', payroll.managementBonus);
    addRow('فوق العاده شغل', payroll.jobBonus);
    addRow('حق تأهل', payroll.marriageAllowance);
    addRow('بن کارت', payroll.bonCardAllowance);
    addRow('پاداش ماهانه', payroll.monthlyBonus);
    addRow('حق سرپرستی / سرکارگری', payroll.supervisionBonus);
    addRow('پایه سنوات', payroll.seniorityMonthly);
    addRow('اضافه‌کار عادی', payroll.regularOvertimePay);
    addRow('اضافه‌کار تعطیلی / جمعه', payroll.holidayOvertimePay);
    addRow('نوبت‌کاری', payroll.shiftAllowancePay);
    addRow('روند به بالای خالص', payroll.roundingUp);
    addRow('جمع اضافات', payroll.grossAdditions);

    sPay.appendRow([TextCellValue(''), TextCellValue('')]);
    sPay.appendRow([TextCellValue('شرح کسورات (ریال)'), TextCellValue('مبلغ')]);
    addRow('کسر روندینگ ماه قبل', payroll.prevMonthRounding);
    addRow('بیمه تکمیلی', payroll.supplementaryInsurance);
    addRow('صندوق قرض الحسنه شرکت', payroll.savingsFund);
    addRow('مساعده بن کارت', payroll.bonCardAdvanceDeduction);
    addRow('اقساط وام شرکت', payroll.loanDeduction);
    addRow('بیمه تامین اجتماعی (۷٪)', payroll.socialSecurityInsurance);
    addRow('مالیات حقوق', payroll.incomeTax);
    addRow('جمع کسورات', payroll.totalDeductions);
    sPay.appendRow([TextCellValue('خالص دریافتی'), DoubleCellValue(payroll.netPay.roundToDouble())]);
    sPay.appendRow([TextCellValue('هزینه مأموریت (جداگانه)'), DoubleCellValue(payroll.missionTotalCost.roundToDouble())]);

    // شیت ۲: کارکرد روزانه
    final sAtt = excel['Attendance'];
    sAtt.appendRow([
      TextCellValue('تاریخ'),
      TextCellValue('ورود'),
      TextCellValue('خروج'),
      TextCellValue('استراحت (دقیقه)'),
      TextCellValue('کارکرد مفید (دقیقه)'),
      TextCellValue('نوع شیفت'),
      TextCellValue('وضعیت'),
      TextCellValue('توضیحات'),
    ]);
    for (final e in entries) {
      sAtt.appendRow([
        TextCellValue('${e.year}/${e.month}/${e.day}'),
        TextCellValue('${e.checkInHour}:${e.checkInMinute.toString().padLeft(2, '0')}'),
        TextCellValue('${e.checkOutHour}:${e.checkOutMinute.toString().padLeft(2, '0')}'),
        IntCellValue(e.breakMinutes),
        IntCellValue(e.netMinutes),
        TextCellValue(e.shiftKind.label),
        TextCellValue(e.status.label),
        TextCellValue(e.note),
      ]);
    }

    // شیت ۳: مرخصی و مأموریت
    final sExtra = excel['Leaves_Missions'];
    sExtra.appendRow([TextCellValue('نوع'), TextCellValue('تاریخ'), TextCellValue('مدت / مقصد'), TextCellValue('هزینه/وضعیت')]);
    for (final l in leaves) {
      sExtra.appendRow([
        TextCellValue('مرخصی ${l.leaveType}'),
        TextCellValue('${l.year}/${l.month}/${l.day}'),
        TextCellValue('${l.durationMinutes} دقیقه'),
        TextCellValue(l.isPaid ? 'با حقوق' : 'بدون حقوق'),
      ]);
    }
    for (final m in missions) {
      sExtra.appendRow([
        TextCellValue('مأموریت'),
        TextCellValue('${m.year}/${m.month}/${m.day}'),
        TextCellValue(m.destination),
        DoubleCellValue(m.totalCost.roundToDouble()),
      ]);
    }

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/salary_${payroll.year}_${payroll.month}.xlsx');
    final bytes = excel.save();
    if (bytes != null) {
      await file.writeAsBytes(bytes, flush: true);
      await Share.shareXFiles([XFile(file.path)], text: 'گزارش اکسل حقوق $monthName ${payroll.year}');
    }
  }

  static Future<void> exportCsv({
    required MonthlyPayrollResult payroll,
    required List<WorkEntry> entries,
  }) async {
    final buf = StringBuffer();
    buf.writeln('تاریخ,ورود,خروج,استراحت_دقیقه,کارکرد_دقیقه,شیفت,وضعیت,یادداشت');
    for (final e in entries) {
      buf.writeln('${e.year}/${e.month}/${e.day},${e.checkInHour}:${e.checkInMinute},${e.checkOutHour}:${e.checkOutMinute},${e.breakMinutes},${e.netMinutes},${e.shiftKind.label},${e.status.label},"${e.note.replaceAll('"', '""')}"');
    }
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/attendance_${payroll.year}_${payroll.month}.csv');
    await file.writeAsString(buf.toString(), encoding: utf8, flush: true);
    await Share.shareXFiles([XFile(file.path)], text: 'گزارش CSV کارکرد ${payroll.year}/${payroll.month}');
  }

  static Future<void> exportPdf({
    required WorkProfile profile,
    required MonthlyPayrollResult payroll,
    required List<WorkEntry> entries,
  }) async {
    final fontData = await rootBundle.load('assets/fonts/Vazirmatn-Regular.ttf');
    final faFont = pw.Font.ttf(fontData);
    final doc = pw.Document(
      theme: pw.ThemeData.withFont(base: faFont, bold: faFont),
    );
    final monthName = JalaliDate.monthNames[payroll.month - 1];

    // حذف نیم‌فاصله (ZWNJ) برای جلوگیری از کاراکترهای اضافی در خروجی PDF
    String clean(String s) => s
        .replaceAll('\u200c', ' ')
        .replaceAll('\u200d', '')
        .replaceAll('\u200e', '')
        .replaceAll('\u200f', '')
        .replaceAll('  ', ' ');

    String fmt(num v) => FaFormat.money(v, unit: CurrencyUnit.rial, withUnit: false, persian: true);

    final additions = <List<String>>[
      [fmt(payroll.baseSalary), 'حقوق پایه'],
      [fmt(payroll.housingAllowance), 'حق مسکن'],
      [fmt(payroll.groceryAllowance), 'بن کارگری'],
      if (payroll.childAllowance > 0) [fmt(payroll.childAllowance), 'حق اولاد'],
      if (payroll.managementBonus > 0) [fmt(payroll.managementBonus), 'پاداش مدیریت'],
      if (payroll.jobBonus > 0) [fmt(payroll.jobBonus), 'فوق العاده شغل'],
      if (payroll.marriageAllowance > 0) [fmt(payroll.marriageAllowance), 'حق تأهل'],
      if (payroll.bonCardAllowance > 0) [fmt(payroll.bonCardAllowance), 'بن کارت'],
      if (payroll.monthlyBonus > 0) [fmt(payroll.monthlyBonus), 'پاداش ماهانه'],
      if (payroll.supervisionBonus > 0) [fmt(payroll.supervisionBonus), 'حق سرپرستی / سرکارگری'],
      if (payroll.seniorityMonthly > 0) [fmt(payroll.seniorityMonthly), 'پایه سنوات'],
      [fmt(payroll.regularOvertimePay), clean('اضافه کار عادی (${FaFormat.minutesToHm(payroll.regularOvertimeMinutes)})')],
      [fmt(payroll.holidayOvertimePay), clean('اضافه کار تعطیلی / جمعه (${FaFormat.minutesToHm(payroll.holidayOvertimeMinutes)})')],
      if (payroll.shiftAllowancePay > 0) [fmt(payroll.shiftAllowancePay), 'فوق العاده نوبت کاری'],
      if (payroll.nightBonusPay > 0) [fmt(payroll.nightBonusPay), 'فوق العاده شب کاری'],
      if (payroll.roundingUp > 0) [fmt(payroll.roundingUp), 'روند به بالای خالص دریافتی'],
      [fmt(payroll.grossAdditions), 'مجموع اضافات'],
    ];

    final deductions = <List<String>>[
      if (payroll.prevMonthRounding > 0) [fmt(payroll.prevMonthRounding), 'کسر روندینگ ماه قبل'],
      if (payroll.supplementaryInsurance > 0) [fmt(payroll.supplementaryInsurance), 'بیمه تکمیلی'],
      if (payroll.savingsFund > 0) [fmt(payroll.savingsFund), 'صندوق قرض الحسنه شرکت'],
      if (payroll.bonCardAdvanceDeduction > 0) [fmt(payroll.bonCardAdvanceDeduction), 'مساعده بن کارت'],
      ...payroll.activeLoans.map((l) => [fmt(l.monthlyInstallment), 'قسط وام: ${l.title}']),
      if (payroll.deficitDeduction > 0) [fmt(payroll.deficitDeduction), 'کسری کار'],
      if (payroll.unpaidLeaveDeduction > 0) [fmt(payroll.unpaidLeaveDeduction), 'مرخصی بدون حقوق'],
      [fmt(payroll.socialSecurityInsurance), 'بیمه تامین اجتماعی (۷٪)'],
      [fmt(payroll.incomeTax), 'مالیات حقوق'],
      if (payroll.otherDeductions > 0) [fmt(payroll.otherDeductions), 'سایر کسورات'],
      [fmt(payroll.totalDeductions), 'مجموع کسورات'],
    ];

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: pw.TextDirection.rtl,
        build: (ctx) => [
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              color: PdfColors.teal700,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  clean('$monthName ${FaFormat.toPersianDigits('${payroll.year}')}'),
                  style: const pw.TextStyle(color: PdfColors.white, fontSize: 13),
                ),
                pw.Text(
                  clean('فیش حقوقی - ${profile.name}'),
                  style: pw.TextStyle(color: PdfColors.white, fontSize: 16, fontWeight: pw.FontWeight.bold),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            clean('شرکت: ${profile.companyName.isEmpty ? '-' : profile.companyName}  |  شماره پرسنلی: ${profile.personnelCode.isEmpty ? '-' : profile.personnelCode}  |  تعداد تردد ثبت شده: ${FaFormat.toPersianDigits('${entries.length}')}'),
            style: const pw.TextStyle(fontSize: 10),
          ),
          pw.SizedBox(height: 12),
          pw.Text(clean('پرداختی ها (اضافات) - ریال'), style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: PdfColors.teal800)),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: ['مبلغ (ریال)', 'شرح'],
            data: additions,
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.teal600),
            cellAlignment: pw.Alignment.centerRight,
          ),
          pw.SizedBox(height: 14),
          pw.Text(clean('کسورات - ریال'), style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: PdfColors.red800)),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headers: ['مبلغ (ریال)', 'شرح'],
            data: deductions,
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.red600),
            cellAlignment: pw.Alignment.centerRight,
          ),
          pw.SizedBox(height: 14),
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: PdfColors.grey200,
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  '${fmt(payroll.netPay)} ریال',
                  style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold, color: PdfColors.teal900),
                ),
                pw.Text(
                  'خالص دریافتی قابل پرداخت:',
                  style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
                ),
              ],
            ),
          ),
          if (payroll.missionTotalCost > 0) ...[
            pw.SizedBox(height: 8),
            pw.Text(
              'جمع هزینه مأموریت (جدا از حقوق پایه): ${fmt(payroll.missionTotalCost)} ریال',
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.blueGrey800),
            ),
          ],
        ],
      ),
    );

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/payslip_${payroll.year}_${payroll.month}.pdf');
    await file.writeAsBytes(await doc.save(), flush: true);
    await Share.shareXFiles([XFile(file.path)], text: 'گزارش PDF فیش حقوقی $monthName ${payroll.year}');
  }
}
