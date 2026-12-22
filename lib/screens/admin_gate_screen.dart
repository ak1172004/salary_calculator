import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../utils/security.dart';
import '../widgets/common_widgets.dart';
import 'admin_panel_screen.dart';

class AdminGateScreen extends StatefulWidget {
  final WorkProfile profile;
  final VoidCallback onChanged;
  const AdminGateScreen({super.key, required this.profile, required this.onChanged});

  @override
  State<AdminGateScreen> createState() => _AdminGateScreenState();
}

class _AdminGateScreenState extends State<AdminGateScreen> {
  final _passCtrl = TextEditingController();
  bool _unlocked = false;
  String? _error;

  Future<void> _verify() async {
    final p = widget.profile;
    if (p.lockedUntil != null) {
      final until = DateTime.tryParse(p.lockedUntil!);
      if (until != null && DateTime.now().isBefore(until)) {
        setState(() => _error = 'پنل به‌دلیل تلاش ناموفق موقتاً قفل شده است.');
        return;
      }
    }
    final ok = SecurityUtils.verifySecret(_passCtrl.text.trim(), p.adminSalt, p.adminPasswordHash);
    if (ok) {
      await AppDatabase.instance.updateProfile(WorkProfile.fromMap({...p.toMap(), 'failed_attempts': 0, 'locked_until': null}));
      setState(() {
        _unlocked = true;
        _error = null;
      });
    } else {
      final attempts = p.failedAttempts + 1;
      final lock = attempts >= 5 ? DateTime.now().add(const Duration(minutes: 2)).toIso8601String() : null;
      await AppDatabase.instance.updateProfile(WorkProfile.fromMap({...p.toMap(), 'failed_attempts': attempts, 'locked_until': lock}));
      setState(() => _error = attempts >= 5 ? '۵ تلاش ناموفق! پنل به مدت ۲ دقیقه قفل شد.' : 'رمز عبور اشتباه است.');
    }
  }

  void _recover() {
    final ansCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('بازیابی رمز مدیر'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(widget.profile.recoveryQuestion, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          TextField(controller: ansCtrl, decoration: const InputDecoration(labelText: 'پاسخ امنیتی')),
          const SizedBox(height: 8),
          TextField(controller: newPassCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'رمز جدید')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('انصراف')),
          FilledButton(
            onPressed: () async {
              final ok = SecurityUtils.verifySecret(ansCtrl.text.trim().toLowerCase(), widget.profile.adminSalt, widget.profile.recoveryAnswerHash);
              if (ok && newPassCtrl.text.trim().length >= 4) {
                final hash = SecurityUtils.hashSecret(newPassCtrl.text.trim(), widget.profile.adminSalt);
                await AppDatabase.instance.updateProfile(WorkProfile.fromMap({...widget.profile.toMap(), 'admin_password_hash': hash, 'failed_attempts': 0, 'locked_until': null}));
                Navigator.pop(ctx);
                setState(() {
                  _unlocked = true;
                  _error = null;
                });
              }
            },
            child: const Text('تغییر رمز'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_unlocked) {
      return AdminPanelScreen(profile: widget.profile, onChanged: widget.onChanged);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('ورود به پنل مدیریت')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: AppCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.admin_panel_settings_rounded, size: 48, color: AppColors.primary),
                const SizedBox(height: 10),
                Text('پنل مدیریت «${widget.profile.name}»', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 14),
                TextField(controller: _passCtrl, obscureText: true, decoration: const InputDecoration(labelText: 'رمز مدیر', prefixIcon: Icon(Icons.lock_outline))),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
                ],
                const SizedBox(height: 14),
                FilledButton(onPressed: _verify, child: const Text('ورود امن')),
                TextButton(onPressed: _recover, child: const Text('فراموشی رمز عبور؟')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
