import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/models.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, 'salary_calculator_v2.db');
    _db = await openDatabase(
      fullPath,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
    return _db!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE profiles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        company_name TEXT DEFAULT '',
        personnel_code TEXT DEFAULT '',
        admin_password_hash TEXT NOT NULL,
        admin_salt TEXT NOT NULL,
        recovery_question TEXT DEFAULT '',
        recovery_answer_hash TEXT NOT NULL,
        auto_lock_minutes INTEGER DEFAULT 5,
        failed_attempts INTEGER DEFAULT 0,
        locked_until TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE legal_years (
        year INTEGER PRIMARY KEY,
        label TEXT NOT NULL,
        min_monthly_salary REAL NOT NULL,
        housing_allowance REAL NOT NULL,
        grocery_allowance REAL NOT NULL,
        marriage_allowance REAL NOT NULL,
        child_allowance_per_child REAL NOT NULL,
        seniority_monthly REAL NOT NULL,
        monthly_standard_hours INTEGER NOT NULL,
        daily_standard_hours REAL NOT NULL,
        overtime_multiplier REAL NOT NULL,
        night_bonus_rate REAL NOT NULL,
        shift_rate_1 REAL NOT NULL,
        shift_rate_2 REAL NOT NULL,
        shift_rate_3 REAL NOT NULL,
        friday_bonus_rate REAL NOT NULL,
        holiday_bonus_rate REAL NOT NULL,
        worker_insurance_rate REAL NOT NULL,
        employer_insurance_rate REAL NOT NULL,
        tax_free_monthly REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE salary_configs (
        profile_id INTEGER PRIMARY KEY,
        legal_year INTEGER NOT NULL,
        base_monthly_salary REAL NOT NULL,
        seniority_monthly REAL NOT NULL,
        job_bonus REAL NOT NULL,
        supervision_bonus REAL NOT NULL,
        management_bonus REAL NOT NULL,
        monthly_bonus REAL NOT NULL,
        housing_allowance REAL NOT NULL,
        grocery_allowance REAL NOT NULL,
        is_married INTEGER NOT NULL,
        marriage_allowance REAL NOT NULL,
        children_count INTEGER NOT NULL,
        child_allowance_per_child REAL NOT NULL,
        bon_card_allowance REAL NOT NULL,
        other_fixed_allowances REAL NOT NULL,
        other_variable_allowances REAL NOT NULL,
        shift_allowance_type INTEGER NOT NULL,
        monthly_standard_hours INTEGER NOT NULL,
        daily_standard_hours REAL NOT NULL,
        overtime_multiplier REAL NOT NULL,
        night_bonus_rate REAL NOT NULL,
        friday_bonus_rate REAL NOT NULL,
        holiday_bonus_rate REAL NOT NULL,
        apply_insurance INTEGER NOT NULL,
        worker_insurance_rate REAL NOT NULL,
        employer_insurance_rate REAL NOT NULL,
        apply_tax INTEGER NOT NULL,
        tax_free_monthly REAL NOT NULL,
        supplementary_insurance REAL NOT NULL,
        savings_fund REAL NOT NULL,
        bon_card_advance_deduction REAL NOT NULL,
        prev_month_rounding REAL NOT NULL,
        other_deductions REAL NOT NULL,
        round_net_pay_up INTEGER NOT NULL,
        annual_leave_quota_minutes INTEGER NOT NULL,
        leave_balance_adjustment_minutes INTEGER NOT NULL,
        show_in_toman INTEGER NOT NULL,
        FOREIGN KEY (profile_id) REFERENCES profiles(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE shift_patterns (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        profile_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        start_year INTEGER NOT NULL,
        start_month INTEGER NOT NULL,
        start_day INTEGER NOT NULL,
        morning_days INTEGER NOT NULL,
        morning_start_h INTEGER NOT NULL,
        morning_start_m INTEGER NOT NULL,
        morning_end_h INTEGER NOT NULL,
        morning_end_m INTEGER NOT NULL,
        afternoon_days INTEGER NOT NULL,
        afternoon_start_h INTEGER NOT NULL,
        afternoon_start_m INTEGER NOT NULL,
        afternoon_end_h INTEGER NOT NULL,
        afternoon_end_m INTEGER NOT NULL,
        night_days INTEGER NOT NULL,
        night_start_h INTEGER NOT NULL,
        night_start_m INTEGER NOT NULL,
        night_end_h INTEGER NOT NULL,
        night_end_m INTEGER NOT NULL,
        rest_after_morning INTEGER NOT NULL,
        rest_after_night INTEGER NOT NULL,
        default_break_minutes INTEGER NOT NULL,
        is_active INTEGER NOT NULL,
        FOREIGN KEY (profile_id) REFERENCES profiles(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE work_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        profile_id INTEGER NOT NULL,
        year INTEGER NOT NULL,
        month INTEGER NOT NULL,
        day INTEGER NOT NULL,
        check_in_h INTEGER NOT NULL,
        check_in_m INTEGER NOT NULL,
        check_out_h INTEGER NOT NULL,
        check_out_m INTEGER NOT NULL,
        break_minutes INTEGER NOT NULL,
        shift_kind TEXT NOT NULL,
        status TEXT NOT NULL,
        note TEXT DEFAULT '',
        is_manual_override INTEGER DEFAULT 0,
        manual_worked_minutes INTEGER,
        manual_overtime_minutes INTEGER,
        manual_night_minutes INTEGER,
        manual_friday_minutes INTEGER,
        manual_holiday_minutes INTEGER,
        manual_pay_override REAL,
        override_reason TEXT DEFAULT '',
        updated_at TEXT NOT NULL,
        FOREIGN KEY (profile_id) REFERENCES profiles(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE leaves (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        profile_id INTEGER NOT NULL,
        year INTEGER NOT NULL,
        month INTEGER NOT NULL,
        day INTEGER NOT NULL,
        is_hourly INTEGER NOT NULL,
        start_h INTEGER NOT NULL,
        start_m INTEGER NOT NULL,
        end_h INTEGER NOT NULL,
        end_m INTEGER NOT NULL,
        duration_minutes INTEGER NOT NULL,
        leave_type TEXT NOT NULL,
        is_paid INTEGER NOT NULL,
        note TEXT DEFAULT '',
        FOREIGN KEY (profile_id) REFERENCES profiles(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE missions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        profile_id INTEGER NOT NULL,
        year INTEGER NOT NULL,
        month INTEGER NOT NULL,
        day INTEGER NOT NULL,
        destination TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL,
        transport_cost REAL NOT NULL,
        food_cost REAL NOT NULL,
        lodging_cost REAL NOT NULL,
        other_cost REAL NOT NULL,
        status TEXT NOT NULL,
        note TEXT DEFAULT '',
        FOREIGN KEY (profile_id) REFERENCES profiles(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE loans (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        profile_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        loan_type TEXT NOT NULL,
        total_amount REAL NOT NULL,
        monthly_installment REAL NOT NULL,
        total_installments INTEGER NOT NULL,
        paid_installments INTEGER NOT NULL,
        start_year INTEGER NOT NULL,
        start_month INTEGER NOT NULL,
        is_active INTEGER NOT NULL,
        note TEXT DEFAULT '',
        FOREIGN KEY (profile_id) REFERENCES profiles(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE custom_holidays (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        profile_id INTEGER NOT NULL,
        year INTEGER NOT NULL,
        month INTEGER NOT NULL,
        day INTEGER NOT NULL,
        title TEXT NOT NULL,
        FOREIGN KEY (profile_id) REFERENCES profiles(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE audit_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        profile_id INTEGER NOT NULL,
        section TEXT NOT NULL,
        action TEXT NOT NULL,
        old_value TEXT DEFAULT '',
        new_value TEXT DEFAULT '',
        reason TEXT DEFAULT '',
        actor TEXT DEFAULT 'کاربر',
        created_at TEXT NOT NULL,
        FOREIGN KEY (profile_id) REFERENCES profiles(id) ON DELETE CASCADE
      )
    ''');

    // مقداردهی اولیه سال‌های قانونی ۱۴۰۴ و ۱۴۰۵
    await db.insert('legal_years', LegalYearRule.year1404.toMap());
    await db.insert('legal_years', LegalYearRule.year1405.toMap());
  }

  // ---------- Profiles ----------
  Future<List<WorkProfile>> getProfiles() async {
    final db = await database;
    final rows = await db.query('profiles', orderBy: 'id ASC');
    return rows.map(WorkProfile.fromMap).toList();
  }

  Future<int> createProfile(
    WorkProfile profile, {
    SalaryConfig? initialConfig,
    ShiftPattern? initialPattern,
  }) async {
    final db = await database;
    final id = await db.insert('profiles', profile.toMap());
    final cfg = initialConfig != null
        ? SalaryConfig.fromMap({...initialConfig.toMap(), 'profile_id': id})
        : SalaryConfig(profileId: id);
    await db.insert('salary_configs', cfg.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    final pat = initialPattern != null
        ? ShiftPattern.fromMap({...initialPattern.toMap(), 'profile_id': id})
        : ShiftPattern(profileId: id);
    await db.insert('shift_patterns', pat.toMap());
    await addAudit(AuditLogEntry(
      profileId: id,
      section: 'پروفایل',
      action: 'ایجاد پروفایل جدید',
      newValue: profile.name,
      actor: 'مدیر',
      createdAt: DateTime.now().toIso8601String(),
    ));
    return id;
  }

  Future<void> updateProfile(WorkProfile profile) async {
    final db = await database;
    await db.update('profiles', profile.toMap(), where: 'id = ?', whereArgs: [profile.id]);
  }

  Future<void> deleteProfile(int profileId) async {
    final db = await database;
    await db.delete('profiles', where: 'id = ?', whereArgs: [profileId]);
  }

  // ---------- Legal Years ----------
  Future<List<LegalYearRule>> getLegalYears() async {
    final db = await database;
    final rows = await db.query('legal_years', orderBy: 'year DESC');
    return rows.map(LegalYearRule.fromMap).toList();
  }

  Future<void> upsertLegalYear(LegalYearRule rule) async {
    final db = await database;
    await db.insert('legal_years', rule.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // ---------- Salary Config ----------
  Future<SalaryConfig> getSalaryConfig(int profileId) async {
    final db = await database;
    final rows = await db.query('salary_configs', where: 'profile_id = ?', whereArgs: [profileId]);
    if (rows.isEmpty) {
      final def = SalaryConfig(profileId: profileId);
      await db.insert('salary_configs', def.toMap());
      return def;
    }
    return SalaryConfig.fromMap(rows.first);
  }

  Future<void> saveSalaryConfig(SalaryConfig config, {String actor = 'مدیر', String reason = 'ویرایش تنظیمات حقوقی'}) async {
    final db = await database;
    await db.insert('salary_configs', config.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    await addAudit(AuditLogEntry(
      profileId: config.profileId,
      section: 'تنظیمات حقوق',
      action: 'به‌روزرسانی تنظیمات',
      newValue: 'سال ${config.legalYear} - پایه ${config.baseMonthlySalary.round()}',
      reason: reason,
      actor: actor,
      createdAt: DateTime.now().toIso8601String(),
    ));
  }

  // ---------- Shift Patterns ----------
  Future<ShiftPattern> getActiveShiftPattern(int profileId) async {
    final db = await database;
    final rows = await db.query('shift_patterns',
        where: 'profile_id = ? AND is_active = 1', whereArgs: [profileId], limit: 1);
    if (rows.isEmpty) {
      final def = ShiftPattern(profileId: profileId);
      final id = await db.insert('shift_patterns', def.toMap());
      return ShiftPattern.fromMap({...def.toMap(), 'id': id});
    }
    return ShiftPattern.fromMap(rows.first);
  }

  Future<void> saveShiftPattern(ShiftPattern pattern, {String actor = 'مدیر'}) async {
    final db = await database;
    if (pattern.id != null) {
      await db.update('shift_patterns', pattern.toMap(), where: 'id = ?', whereArgs: [pattern.id]);
    } else {
      await db.update('shift_patterns', {'is_active': 0},
          where: 'profile_id = ?', whereArgs: [pattern.profileId]);
      await db.insert('shift_patterns', pattern.toMap());
    }
    await addAudit(AuditLogEntry(
      profileId: pattern.profileId,
      section: 'شیفت کاری',
      action: 'تغییر چرخه شیفت',
      newValue: '${pattern.morningDays} صبح / ${pattern.restAfterMorning} استراحت / ${pattern.nightDays} شب / ${pattern.restAfterNight} استراحت',
      actor: actor,
      createdAt: DateTime.now().toIso8601String(),
    ));
  }

  // ---------- Work Entries ----------
  Future<List<WorkEntry>> getEntries(int profileId, {int? year, int? month}) async {
    final db = await database;
    if (year != null && month != null) {
      final rows = await db.query('work_entries',
          where: 'profile_id = ? AND year = ? AND month = ?',
          whereArgs: [profileId, year, month],
          orderBy: 'day DESC, id DESC');
      return rows.map(WorkEntry.fromMap).toList();
    }
    final rows = await db.query('work_entries',
        where: 'profile_id = ?', whereArgs: [profileId], orderBy: 'year DESC, month DESC, day DESC');
    return rows.map(WorkEntry.fromMap).toList();
  }

  Future<int> saveEntry(WorkEntry entry, {String actor = 'کاربر'}) async {
    final db = await database;
    int id;
    if (entry.id != null) {
      await db.update('work_entries', entry.toMap(), where: 'id = ?', whereArgs: [entry.id]);
      id = entry.id!;
      await addAudit(AuditLogEntry(
        profileId: entry.profileId,
        section: 'تردد روزانه',
        action: entry.isManualOverride ? 'اصلاح دستی کارکرد' : 'ویرایش تردد',
        newValue: '${entry.year}/${entry.month}/${entry.day} (${entry.checkInHour}:${entry.checkInMinute}-${entry.checkOutHour}:${entry.checkOutMinute})',
        reason: entry.overrideReason,
        actor: actor,
        createdAt: DateTime.now().toIso8601String(),
      ));
    } else {
      id = await db.insert('work_entries', entry.toMap());
    }
    return id;
  }

  Future<void> deleteEntry(int id, int profileId) async {
    final db = await database;
    await db.delete('work_entries', where: 'id = ?', whereArgs: [id]);
    await addAudit(AuditLogEntry(
      profileId: profileId,
      section: 'تردد روزانه',
      action: 'حذف تردد',
      oldValue: 'ID=$id',
      actor: 'کاربر',
      createdAt: DateTime.now().toIso8601String(),
    ));
  }

  // ---------- Leaves ----------
  Future<List<LeaveRecord>> getLeaves(int profileId) async {
    final db = await database;
    final rows = await db.query('leaves',
        where: 'profile_id = ?', whereArgs: [profileId], orderBy: 'year DESC, month DESC, day DESC');
    return rows.map(LeaveRecord.fromMap).toList();
  }

  Future<int> saveLeave(LeaveRecord r) async {
    final db = await database;
    if (r.id != null) {
      await db.update('leaves', r.toMap(), where: 'id = ?', whereArgs: [r.id]);
      return r.id!;
    }
    return db.insert('leaves', r.toMap());
  }

  Future<void> deleteLeave(int id) async {
    final db = await database;
    await db.delete('leaves', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Missions ----------
  Future<List<MissionRecord>> getMissions(int profileId) async {
    final db = await database;
    final rows = await db.query('missions',
        where: 'profile_id = ?', whereArgs: [profileId], orderBy: 'year DESC, month DESC, day DESC');
    return rows.map(MissionRecord.fromMap).toList();
  }

  Future<int> saveMission(MissionRecord r) async {
    final db = await database;
    if (r.id != null) {
      await db.update('missions', r.toMap(), where: 'id = ?', whereArgs: [r.id]);
      return r.id!;
    }
    return db.insert('missions', r.toMap());
  }

  Future<void> deleteMission(int id) async {
    final db = await database;
    await db.delete('missions', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Loans ----------
  Future<List<LoanRecord>> getLoans(int profileId) async {
    final db = await database;
    final rows = await db.query('loans', where: 'profile_id = ?', whereArgs: [profileId], orderBy: 'id DESC');
    return rows.map(LoanRecord.fromMap).toList();
  }

  Future<int> saveLoan(LoanRecord r) async {
    final db = await database;
    if (r.id != null) {
      await db.update('loans', r.toMap(), where: 'id = ?', whereArgs: [r.id]);
      return r.id!;
    }
    return db.insert('loans', r.toMap());
  }

  Future<void> deleteLoan(int id) async {
    final db = await database;
    await db.delete('loans', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Custom Holidays ----------
  Future<List<CustomHoliday>> getCustomHolidays(int profileId) async {
    final db = await database;
    final rows = await db.query('custom_holidays',
        where: 'profile_id = ?', whereArgs: [profileId], orderBy: 'year DESC, month ASC, day ASC');
    return rows.map(CustomHoliday.fromMap).toList();
  }

  Future<int> addCustomHoliday(CustomHoliday h) async {
    final db = await database;
    return db.insert('custom_holidays', h.toMap());
  }

  Future<void> deleteCustomHoliday(int id) async {
    final db = await database;
    await db.delete('custom_holidays', where: 'id = ?', whereArgs: [id]);
  }

  // ---------- Audit Logs ----------
  Future<List<AuditLogEntry>> getAuditLogs(int profileId, {int limit = 150}) async {
    final db = await database;
    final rows = await db.query('audit_logs',
        where: 'profile_id = ?', whereArgs: [profileId], orderBy: 'id DESC', limit: limit);
    return rows.map(AuditLogEntry.fromMap).toList();
  }

  Future<void> addAudit(AuditLogEntry log) async {
    final db = await database;
    await db.insert('audit_logs', log.toMap());
  }

  // ---------- Full Backup Export / Import ----------
  Future<Map<String, dynamic>> exportAllData() async {
    final db = await database;
    return {
      'exported_at': DateTime.now().toIso8601String(),
      'profiles': await db.query('profiles'),
      'legal_years': await db.query('legal_years'),
      'salary_configs': await db.query('salary_configs'),
      'shift_patterns': await db.query('shift_patterns'),
      'work_entries': await db.query('work_entries'),
      'leaves': await db.query('leaves'),
      'missions': await db.query('missions'),
      'loans': await db.query('loans'),
      'custom_holidays': await db.query('custom_holidays'),
      'audit_logs': await db.query('audit_logs'),
    };
  }

  Future<void> restoreAllData(Map<String, dynamic> dump) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.execute('PRAGMA foreign_keys = OFF');
      for (final tbl in [
        'audit_logs',
        'custom_holidays',
        'loans',
        'missions',
        'leaves',
        'work_entries',
        'shift_patterns',
        'salary_configs',
        'profiles',
        'legal_years',
      ]) {
        await txn.delete(tbl);
      }
      for (final tbl in [
        'legal_years',
        'profiles',
        'salary_configs',
        'shift_patterns',
        'work_entries',
        'leaves',
        'missions',
        'loans',
        'custom_holidays',
        'audit_logs',
      ]) {
        final list = (dump[tbl] as List<dynamic>?) ?? [];
        for (final row in list) {
          await txn.insert(tbl, Map<String, dynamic>.from(row as Map));
        }
      }
      await txn.execute('PRAGMA foreign_keys = ON');
    });
  }
}
