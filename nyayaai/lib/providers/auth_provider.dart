import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';

// Auth state
class AuthState {
  final bool   isLoggedIn;
  final String userName;
  final String userEmail;
  final bool   isLoading;
  final String? error;

  const AuthState({
    this.isLoggedIn  = false,
    this.userName    = '',
    this.userEmail   = '',
    this.isLoading   = false,
    this.error,
  });

  AuthState copyWith({
    bool?   isLoggedIn,
    String? userName,
    String? userEmail,
    bool?   isLoading,
    String? error,
  }) => AuthState(
    isLoggedIn: isLoggedIn ?? this.isLoggedIn,
    userName:   userName   ?? this.userName,
    userEmail:  userEmail  ?? this.userEmail,
    isLoading:  isLoading  ?? this.isLoading,
    error:      error,
  );
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService _auth;

  AuthNotifier(this._auth) : super(const AuthState()) {
    _init();
  }

  void _init() {
    if (_auth.isLoggedIn) {
      final u = _auth.currentUser!;
      state = AuthState(isLoggedIn: true, userName: u.name, userEmail: u.email);
    }
  }

  Future<void> login(String email, String password) async {
    state = state.copyWith(isLoading: true);
    try {
      await _auth.login(email, password);
      final u = _auth.currentUser!;
      state = AuthState(isLoggedIn: true, userName: u.name, userEmail: u.email);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> register(String name, String email, String password) async {
    state = state.copyWith(isLoading: true);
    try {
      await _auth.register(name, email, password);
      state = AuthState(isLoggedIn: true, userName: name, userEmail: email);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> logout() async {
    await _auth.logout();
    state = const AuthState();
  }

  Future<void> updateProfile(String name) async {
    await _auth.updateProfile(name);
    state = state.copyWith(userName: name);
  }

  void clearError() => state = state.copyWith(error: null);
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.read(authServiceProvider));
});
