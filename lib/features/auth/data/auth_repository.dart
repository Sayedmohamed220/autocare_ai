import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppUser {
  final String name;
  final String email;
  const AppUser(this.name, this.email);
}

/// الواجهة جاهزة لاستبدالها بـ Firebase Auth أو الـ API.
abstract class AuthRepository {
  AppUser? get currentUser;
  Future<String?> signUp(String name, String email, String password); // يرجّع رسالة خطأ أو null
  Future<String?> logIn(String email, String password);
  Future<void> logOut();
}

/// حساب محلي على الجهاز (للتطوير والعرض). مش بديل عن تسجيل دخول حقيقي أونلاين.
class LocalAuthRepository implements AuthRepository {
  final SharedPreferences _p;
  LocalAuthRepository(this._p);

  static const _userKey = 'auth_user';
  static const _sessionKey = 'auth_session';

  String _hash(String email, String pw) => sha256.convert(utf8.encode('${email.toLowerCase()}:$pw')).toString();

  Map<String, dynamic>? _stored() {
    final raw = _p.getString(_userKey);
    return raw == null ? null : jsonDecode(raw) as Map<String, dynamic>;
  }

  @override
  AppUser? get currentUser {
    if (!(_p.getBool(_sessionKey) ?? false)) return null;
    final u = _stored();
    return u == null ? null : AppUser(u['name'] as String, u['email'] as String);
  }

  @override
  Future<String?> signUp(String name, String email, String password) async {
    if (_stored() != null) return 'An account already exists on this device. Please log in.';
    final e = email.trim().toLowerCase();
    await _p.setString(_userKey, jsonEncode({'name': name.trim(), 'email': e, 'hash': _hash(e, password)}));
    await _p.setBool(_sessionKey, true);
    return null;
  }

  @override
  Future<String?> logIn(String email, String password) async {
    final u = _stored();
    final e = email.trim().toLowerCase();
    if (u == null) return 'No account found. Create one first.';
    if (u['email'] != e || u['hash'] != _hash(e, password)) return 'Wrong email or password.';
    await _p.setBool(_sessionKey, true);
    return null;
  }

  @override
  Future<void> logOut() => _p.setBool(_sessionKey, false);
}
