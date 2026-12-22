import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/security.dart';
import '../widgets/common_widgets.dart';

class ProfileSetupScreen extends StatefulWidget {
  final ValueChanged<int> onCreated;
  const ProfileSetupScreen({super.key, required this.onCreated});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _nameCtrl = TextEditingController(text: 'پروفایل اصلی');
  final _companyCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _baseCtrl = TextEditingController(text: '166255500');
  final _passCtrl = TextEditingController();
  final _qCtrl = TextEditingController(text: 'نام اولین شرکت محل کار؟');
  final _aCtrl = TextEditingController();
  bool _useSample1404 = false;
  bool _saving = false;

  Future<void> _submit() async {
    if (_nameCtrl.text.trim().isEmpty || _passCtrl.text.trim().length < 4 || _aCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('نام پروفایل، رمز مدیر (حداقل ۴ کاراکتر) و پاسخ بازیابی الزامی است')),
      );
      return;
    }
    setState(() => _saving = true);
    final salt = SecurityUtils.generateSalt();
    final passHash = SecurityUtils.hashSecret(_passCtrl.text.trim(), salt);
    final ansHash = SecurityUtils.hashSecret(_aCtrl.text.trim().toLowerCase(), salt);
    final profile = WorkProfile(
      name: _nameCtrl.text.trim(),
      companyName: _companyCtrl.text.trim(),
      personnelCode: _codeCtrl.text.trim(),
      adminPasswordHash: passHash,
      adminSalt: salt,
      recoveryQuestion: _qCtrl.text.trim(),
      recoveryAnswerHash: ansHash,
      createdAt: DateTime.now().toIso8601String(),
    );
    final baseVal = FaFormat.parseNum(_baseCtrl.text);
    final cfg = _useSample1404
        ? SalaryConfig.sample1404(1)
        : SalaryConfig(profileId: 1, baseMonthlySalary: baseVal > 0 ? baseVal : 166255500);
    final id = await AppDatabase.instance.createProfile(
      profile,
      initialConfig: cfg,
      initialPattern: const ShiftPattern(profileId: 1),
    );
    if (!mounted) return;
    widget.onCreated(id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.primary, AppColors.secondary]),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: const Icon(Icons.calculate_rounded, size: 38, color: Colors.white),
                ),
              ),
              const SizedBox(height: 14),
              const Text('Salary Calculator', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
              const Text('راه‌اندازی پروفایل کاری و رمز پنل مدیریت', textAlign: TextAlign.center, style: TextStyle(fontSize: 13)),
              const SizedBox(height: 20),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'نام پروفایل کاری')),
                    const SizedBox(height: 10),
                    TextField(controller: _companyCtrl, decoration: const InputDecoration(labelText: 'نام شرکت / کارگاه')),
                    const SizedBox(height: 10),
                    TextField(controller: _codeCtrl, decoration: const InputDecoration(labelText: 'شماره پرسنلی (اختیاری)')),
                    const SizedBox(height: 10),
                    TextField(controller: _baseCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'پایه حقوق ماهانه (ریال)')),
                    const SizedBox(height: 6),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('بارگذاری الگوی فیش حقوقی نمونه ۱۴۰۴', style: TextStyle(fontSize: 13)),
                      subtitle: const Text('شامل مزایا، نوبت‌کاری ۳ (۲۲.۵٪) و کسورات نمونه', style: TextStyle(fontSize: 11)),
                      value: _useSample1404,
                      onChanged: (v) => setState(() => _useSample1404 = v),
                    ),
                    const Divider(height: 20),
                    TextField(controller: _passCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'رمز پنل مدیریت (حداقل ۴ کاراکتر)', prefixIcon: Icon(Icons.lock_outline))),
                    const SizedBox(height: 10),
                    TextField(controller: _qCtrl, decoration: const InputDecoration(labelText: 'سؤال امنیتی بازیابی رمز')),
                    const SizedBox(height: 10),
                    TextField(controller: _aCtrl, decoration: const InputDecoration(labelText: 'پاسخ سؤال امنیتی')),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _saving ? null : _submit,
                style: FilledButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 15)),
                icon: const Icon(Icons.check_circle_rounded),
                label: Text(_saving ? 'در حال ساخت...' : 'ایجاد پروفایل و ورود به برنامه', style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
