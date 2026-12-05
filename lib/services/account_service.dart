import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/profile.dart';
import 'storage_service.dart';

/// Cuenta local. La contraseña nunca se guarda en texto: solo su hash con sal.
class AccountService {
  static const _saltKey = 'password_salt';
  static const _hashKey = 'password_hash';

  Future<bool> hasAccount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_hashKey);
  }

  Future<void> register(Profile profile, String password) async {
    final random = Random.secure();
    final salt = base64Encode(List.generate(16, (_) => random.nextInt(256)));
    await StorageService().saveProfile(profile);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_saltKey, salt);
    await prefs.setString(_hashKey, _hash(password, salt));
  }

  Future<bool> verifyPassword(String password) async {
    final prefs = await SharedPreferences.getInstance();
    final salt = prefs.getString(_saltKey);
    if (salt == null) return false;
    return _hash(password, salt) == prefs.getString(_hashKey);
  }

  String _hash(String password, String salt) {
    List<int> bytes = utf8.encode('$salt$password');
    for (var i = 0; i < 10000; i++) {
      bytes = sha256.convert(bytes).bytes;
    }
    return base64Encode(bytes);
  }
}
