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
  int _legalYear = 1405;
  int _shiftType = 3; // ۲۲.۵٪ صبح و شب
  bool _isMarried = false;
  int _childrenCount = 0;

  // تمام اقلام فیش حقوقی (ریال)
  final _baseCtrl = TextEditingController(text: '166255500');
  final _seniorityCtrl = TextEditingController(text: '5000000');
  final _housingCtrl = TextEditingController(text: '30000000');
  final _groceryCtrl = TextEditingController(text: '22000000');
  final _jobCtrl = TextEditingController(text: '0');
  final _supCtrl = TextEditingController(text: '0');
  final _mgmtCtrl = TextEditingController(text: '0');
  final _monthlyBonusCtrl = TextEditingController(text: '0');
  final _bonCardCtrl = TextEditingController(text: '0');
  final _suppInsCtrl = TextEditingController(text: '0');
  final _fundCtrl = TextEditingController(text: '0');
  final _bonAdvCtrl = TextEditingController(text: '0');

  final _passCtrl = TextEditingController();
  final _qCtrl = TextEditingController(text: 'نام اولین شرکت محل کار؟');
  final _aCtrl = TextEditingController();
  bool _saving = false;

  void _applyYearDefaults(int year) {
    setState(() {
      _legalYear = year;
      if (year == 1404) {
        _baseCtrl.text = '103909680';
        _seniorityCtrl.text = '2820000';
        _housingCtrl.text = '9000000';
        _groceryCtrl.text = '22000000';
      } else {
        _baseCtrl.text = '166255500';
        _seniorityCtrl.text = '5000000';
        _housingCtrl.text = '30000000';
        _groceryCtrl.text = '22000000';
      }
    });
  }

  Future<void> _submit() async {
    if (_nameCtrl.text.trim().isEmpty || _passCtrl.text.trim().length < 4 || _aCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('عنوان پروفایل، رمز مدیر (حداقل ۴ کاراکتر) و پاسخ بازیابی الزامی است')),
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
    final cfg = SalaryConfig(
      profileId: 1,
      legalYear: _legalYear,
      baseMonthlySalary: FaFormat.parseNum(_baseCtrl.text),
      seniorityMonthly: FaFormat.parseNum(_seniorityCtrl.text),
      housingAllowance: FaFormat.parseNum(_housingCtrl.text),
      groceryAllowance: FaFormat.parseNum(_groceryCtrl.text),
      jobBonus: FaFormat.parseNum(_jobCtrl.text),
      supervisionBonus: FaFormat.parseNum(_supCtrl.text),
      managementBonus: FaFormat.parseNum(_mgmtCtrl.text),
      monthlyBonus: FaFormat.parseNum(_monthlyBonusCtrl.text),
      bonCardAllowance: FaFormat.parseNum(_bonCardCtrl.text),
      isMarried: _isMarried,
      marriageAllowance: 5000000,
      childrenCount: _childrenCount,
      childAllowancePerChild: _legalYear == 1404 ? 10390965 : 16625550,
      shiftAllowanceType: _shiftType,
      taxFreeMonthly: _legalYear == 1404 ? 240000000 : 400000000,
      supplementaryInsurance: FaFormat.parseNum(_suppInsCtrl.text),
      savingsFund: FaFormat.parseNum(_fundCtrl.text),
      bonCardAdvanceDeduction: FaFormat.parseNum(_bonAdvCtrl.text),
    );
    final id = await AppDatabase.instance.createProfile(
      profile,
      initialConfig: cfg,
      initialPattern: ShiftPattern(profileId: 1, startYear: _legalYear),
    );
    if (!mounted) return;
    widget.onCreated(id);
  }

  Widget _num(String label, TextEditingController ctrl) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(controller: ctrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: label)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Image.asset('assets/icon/app_icon.png', width: 76, height: 76),
                ),
              ),
              const SizedBox(height: 12),
              const Text('مزد یار', textAlign: TextAlign.center, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
              const Text('اطلاعات فیش حقوقی خود را وارد کنید (به‌عنوان پروفایل پیش‌فرض ذخیره می‌شود)', textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
              const SizedBox(height: 18),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('اطلاعات پروفایل و سال', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary)),
                    const SizedBox(height: 10),
                    TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'عنوان پروفایل (مثلاً شرکت اصلی)')),
                    const SizedBox(height: 10),
                    Row(children: [
                      Expanded(child: TextField(controller: _companyCtrl, decoration: const InputDecoration(labelText: 'نام شرکت'))),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: _legalYear,
                          decoration: const InputDecoration(labelText: 'سال'),
                          items: const [
                            DropdownMenuItem(value: 1404, child: Text('۱۴۰۴')),
                            DropdownMenuItem(value: 1405, child: Text('۱۴۰۵')),
                          ],
                          onChanged: (v) {
                            if (v != null) _applyYearDefaults(v);
                          },
                        ),
                      ),
                    ]),
                    const SizedBox(height: 10),
                    TextField(controller: _codeCtrl, decoration: const InputDecoration(labelText: 'شماره پرسنلی (اختیاری)')),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('اقلام فیش حقوقی (ریال)', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.secondary)),
                    const SizedBox(height: 10),
                    _num('حقوق پایه ماهانه', _baseCtrl),
                    _num('پایه سنوات', _seniorityCtrl),
                    _num('حق مسکن', _housingCtrl),
                    _num('بن کارگری', _groceryCtrl),
                    _num('فوق‌العاده شغل', _jobCtrl),
                    _num('حق سرپرستی / سرکارگری', _supCtrl),
                    _num('پاداش مدیریت', _mgmtCtrl),
                    _num('پاداش ماهانه', _monthlyBonusCtrl),
                    _num('بن کارت', _bonCardCtrl),
                    DropdownButtonFormField<int>(
                      value: _shiftType,
                      decoration: const InputDecoration(labelText: 'فوق‌العاده نوبت‌کاری'),
                      items: const [
                        DropdownMenuItem(value: 0, child: Text('بدون نوبت‌کاری')),
                        DropdownMenuItem(value: 1, child: Text('نوبت‌کاری ۱ (۱۰٪)')),
                        DropdownMenuItem(value: 2, child: Text('نوبت‌کاری ۲ (۱۵٪)')),
                        DropdownMenuItem(value: 3, child: Text('نوبت‌کاری ۳ - صبح و شب (۲۲.۵٪)')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _shiftType = v);
                      },
                    ),
                    SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('متأهل (حق تأهل)'), value: _isMarried, onChanged: (v) => setState(() => _isMarried = v)),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      const Text('تعداد فرزندان (حق اولاد)'),
                      Row(children: [
                        IconButton.filledTonal(onPressed: _childrenCount > 0 ? () => setState(() => _childrenCount--) : null, icon: const Icon(Icons.remove)),
                        Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text(FaFormat.toPersianDigits('$_childrenCount'), style: const TextStyle(fontWeight: FontWeight.w900))),
                        IconButton.filledTonal(onPressed: () => setState(() => _childrenCount++), icon: const Icon(Icons.add)),
                      ]),
                    ]),
                    const Divider(),
                    const Text('کسورات ثابت ماهانه (ریال)', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.danger)),
                    const SizedBox(height: 8),
                    _num('بیمه تکمیلی', _suppInsCtrl),
                    _num('صندوق قرض‌الحسنه شرکت', _fundCtrl),
                    _num('مساعده بن کارت', _bonAdvCtrl),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('رمز پنل مدیریت', style: TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    TextField(controller: _passCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'رمز مدیر (حداقل ۴ کاراکتر)', prefixIcon: Icon(Icons.lock_outline))),
                    const SizedBox(height: 10),
                    TextField(controller: _qCtrl, decoration: const InputDecoration(labelText: 'سؤال امنیتی بازیابی رمز')),
                    const SizedBox(height: 10),
                    TextField(controller: _aCtrl, decoration: const InputDecoration(labelText: 'پاسخ سؤال امنیتی')),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _saving ? null : _submit,
                style: FilledButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: AppColors.navy, padding: const EdgeInsets.symmetric(vertical: 15)),
                icon: const Icon(Icons.check_circle_rounded),
                label: Text(_saving ? 'در حال ذخیره...' : 'ذخیره پروفایل پیش‌فرض و ورود', style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
