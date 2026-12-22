import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';

/// ابزارهای امنیتی: هش رمز مدیر با Salt و رمزگذاری احراز هویت‌شده فایل بکاپ
class SecurityUtils {
  static String generateSalt([int length = 16]) {
    final rand = Random.secure();
    final bytes = List<int>.generate(length, (_) => rand.nextInt(256));
    return base64Url.encode(bytes);
  }

  /// هش تکراری SHA-256 برای مقاومت در برابر جستجوی سریع رمز
  static String hashSecret(String secret, String salt, {int rounds = 4096}) {
    var digest = utf8.encode('$salt::$secret');
    for (var i = 0; i < rounds; i++) {
      digest = Uint8List.fromList(sha256.convert([...digest, ...utf8.encode(salt)]).bytes);
    }
    return base64Url.encode(digest);
  }

  static bool verifySecret(String secret, String salt, String expectedHash) {
    if (secret.isEmpty || expectedHash.isEmpty) return false;
    final computed = hashSecret(secret, salt);
    if (computed.length != expectedHash.length) return false;
    var diff = 0;
    for (var i = 0; i < computed.length; i++) {
      diff |= computed.codeUnitAt(i) ^ expectedHash.codeUnitAt(i);
    }
    return diff == 0;
  }

  /// مشتق‌سازی کلید از رمز عبور برای رمزگذاری فایل پشتیبان
  static List<int> _deriveKey(String password, List<int> salt) {
    var key = sha256.convert([...salt, ...utf8.encode(password)]).bytes;
    for (var i = 0; i < 2048; i++) {
      key = sha256.convert([...key, ...salt, i & 0xff]).bytes;
    }
    return key;
  }

  static List<int> _keystream(List<int> key, int length) {
    final out = <int>[];
    var counter = 0;
    while (out.length < length) {
      final block = sha256.convert([...key, counter >> 24, (counter >> 16) & 0xff, (counter >> 8) & 0xff, counter & 0xff]).bytes;
      out.addAll(block);
      counter++;
    }
    return out.sublist(0, length);
  }

  /// رمزگذاری متن JSON پشتیبان با Salt و HMAC-SHA256
  static String encryptBackup(String plainJson, String password) {
    final rand = Random.secure();
    final salt = List<int>.generate(16, (_) => rand.nextInt(256));
    final key = _deriveKey(password, salt);
    final plainBytes = utf8.encode(plainJson);
    final stream = _keystream(key, plainBytes.length);
    final cipher = List<int>.generate(plainBytes.length, (i) => plainBytes[i] ^ stream[i]);
    final macKey = sha256.convert([...key, 0x4d, 0x41, 0x43]).bytes;
    final mac = Hmac(sha256, macKey).convert([...salt, ...cipher]).bytes;
    return jsonEncode({
      'format': 'salary_calculator_backup_v2',
      'encrypted': true,
      'salt': base64Encode(salt),
      'mac': base64Encode(mac),
      'payload': base64Encode(cipher),
    });
  }

  /// رمزگشایی و اعتبارسنجی فایل پشتیبان
  static String decryptBackup(String envelopeJson, String password) {
    final map = jsonDecode(envelopeJson) as Map<String, dynamic>;
    if (map['encrypted'] != true) {
      return map['payload'] as String;
    }
    final salt = base64Decode(map['salt'] as String);
    final macExpected = base64Decode(map['mac'] as String);
    final cipher = base64Decode(map['payload'] as String);
    final key = _deriveKey(password, salt);
    final macKey = sha256.convert([...key, 0x4d, 0x41, 0x43]).bytes;
    final macActual = Hmac(sha256, macKey).convert([...salt, ...cipher]).bytes;
    if (macActual.length != macExpected.length) {
      throw Exception('رمز پشتیبان اشتباه است یا فایل آسیب دیده است.');
    }
    var diff = 0;
    for (var i = 0; i < macActual.length; i++) {
      diff |= macActual[i] ^ macExpected[i];
    }
    if (diff != 0) {
      throw Exception('رمز پشتیبان اشتباه است یا فایل دستکاری شده است.');
    }
    final stream = _keystream(key, cipher.length);
    final plainBytes = List<int>.generate(cipher.length, (i) => cipher[i] ^ stream[i]);
    return utf8.decode(plainBytes);
  }
}
