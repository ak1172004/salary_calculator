import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../database/app_database.dart';
import '../utils/security.dart';

class BackupService {
  static Future<void> exportEncryptedBackup(String password) async {
    final dump = await AppDatabase.instance.exportAllData();
    final plain = jsonEncode(dump);
    final encrypted = SecurityUtils.encryptBackup(plain, password);
    final dir = await getTemporaryDirectory();
    final ts = DateTime.now().millisecondsSinceEpoch;
    final file = File('${dir.path}/salary_calculator_backup_$ts.scbak');
    await file.writeAsString(encrypted, encoding: utf8, flush: true);
    await Share.shareXFiles([XFile(file.path)], text: 'پشتیبان رمزگذاری‌شده Salary Calculator');
  }

  static Future<bool> restoreEncryptedBackup(String password) async {
    final res = await FilePicker.platform.pickFiles(type: FileType.any);
    if (res == null || res.files.single.path == null) return false;
    final content = await File(res.files.single.path!).readAsString(encoding: utf8);
    final plain = SecurityUtils.decryptBackup(content, password);
    final dump = jsonDecode(plain) as Map<String, dynamic>;
    await AppDatabase.instance.restoreAllData(dump);
    return true;
  }
}
