// auth_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

/// Provider boolean: true = logged in, false = not logged in
final authProvider = StateNotifierProvider<AuthNotifier, bool>((ref) {
  return AuthNotifier();
});

class AuthNotifier extends StateNotifier<bool> {
  static const String _boxName = 'authBox';
  static const String _keyIsLoggedIn = 'isLoggedIn';
  static const String _keyUsername = 'username';

  AuthNotifier() : super(false) {
    _loadAuthStatus();
  }

  Future<void> _loadAuthStatus() async {
    try {
      final box = await Hive.openBox(_boxName);
      final isLoggedIn = box.get(_keyIsLoggedIn, defaultValue: false) as bool;
      state = isLoggedIn;
    } catch (e) {
      // jika terjadi error, tetap set false (fail-safe)
      state = false;
    }
  }

  /// Simple local login (no server). Untuk sementara password == "12345"
  Future<bool> login(String username, String password) async {
    final box = await Hive.openBox(_boxName);
    // validasi sederhana: username tidak kosong, password '12345'
    if (username.isNotEmpty && password == '12345') {
      await box.put(_keyIsLoggedIn, true);
      await box.put(_keyUsername, username);
      state = true;
      return true;
    }
    // gagal login
    state = false;
    return false;
  }

  Future<void> logout() async {
    final box = await Hive.openBox(_boxName);
    await box.put(_keyIsLoggedIn, false);
    await box.delete(_keyUsername);
    state = false;
  }

  Future<String?> currentUsername() async {
    final box = await Hive.openBox(_boxName);
    return box.get(_keyUsername) as String?;
  }
}
