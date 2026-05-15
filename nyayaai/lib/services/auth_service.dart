import 'package:hive/hive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_constants.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

class AuthUser {
  final String name;
  final String email;
  AuthUser({required this.name, required this.email});
}

class AuthService {
  Box get _box => Hive.box(AppConstants.authBox);

  bool get isLoggedIn => _box.get(AppConstants.keyLoggedIn, defaultValue: false);

  AuthUser? get currentUser {
    if (!isLoggedIn) return null;
    return AuthUser(
      name:  _box.get(AppConstants.keyUserName,  defaultValue: 'User'),
      email: _box.get(AppConstants.keyUserEmail, defaultValue: ''),
    );
  }

  Future<void> login(String email, String password) async {
    // Mock authentication — stores credentials locally
    if (email.isEmpty || password.length < 6) {
      throw Exception('Invalid credentials. Password must be at least 6 characters.');
    }
    await _box.put(AppConstants.keyLoggedIn,  true);
    await _box.put(AppConstants.keyUserEmail, email);
    final name = _box.get(AppConstants.keyUserName, defaultValue: email.split('@').first);
    await _box.put(AppConstants.keyUserName,  name);
  }

  Future<void> register(String name, String email, String password) async {
    if (name.isEmpty || email.isEmpty || password.length < 6) {
      throw Exception('All fields required. Password must be at least 6 characters.');
    }
    await _box.put(AppConstants.keyLoggedIn,  true);
    await _box.put(AppConstants.keyUserName,  name);
    await _box.put(AppConstants.keyUserEmail, email);
  }

  Future<void> logout() async {
    await _box.put(AppConstants.keyLoggedIn, false);
  }

  Future<void> updateProfile(String name) async {
    await _box.put(AppConstants.keyUserName, name);
  }
}
