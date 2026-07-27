import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  final AuthStatus status;
  final String? token;
  final String? userName;
  final String? userEmail;
  final String? errorMessage;
  final bool isLoading;

  const AuthState({
    this.status = AuthStatus.unknown,
    this.token,
    this.userName,
    this.userEmail,
    this.errorMessage,
    this.isLoading = false,
  });

  AuthState copyWith({
    AuthStatus? status,
    String? token,
    String? userName,
    String? userEmail,
    String? errorMessage,
    bool? isLoading,
  }) =>
      AuthState(
        status: status ?? this.status,
        token: token ?? this.token,
        userName: userName ?? this.userName,
        userEmail: userEmail ?? this.userEmail,
        errorMessage: errorMessage,
        isLoading: isLoading ?? this.isLoading,
      );

  bool get isAuthenticated => status == AuthStatus.authenticated;
}

class AuthNotifier extends StateNotifier<AuthState> {
  final FlutterSecureStorage _storage;

  AuthNotifier(this._storage) : super(const AuthState()) {
    _checkExistingToken();
  }

  /// On app start — check if token exists → auto login
  Future<void> _checkExistingToken() async {
    try {
      final token = await _storage.read(key: AppConstants.tokenKey);
      final prefs = await SharedPreferences.getInstance();
      final name  = prefs.getString('user_name') ?? 'User';
      final email = prefs.getString('user_email') ?? '';

      if (token != null && token.isNotEmpty) {
        state = state.copyWith(
          status: AuthStatus.authenticated,
          token: token,
          userName: name,
          userEmail: email,
        );
      } else {
        state = state.copyWith(status: AuthStatus.unauthenticated);
      }
    } catch (_) {
      state = state.copyWith(status: AuthStatus.unauthenticated);
    }
  }

  /// Login — validates credentials, stores token securely
  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    await Future.delayed(const Duration(milliseconds: 1500)); // simulate API

    // Accept demo credentials OR any valid email+password combo (demo mode)
    if (email.trim().isNotEmpty && password.length >= 6) {
      final token = '${AppConstants.demoToken}_${DateTime.now().millisecondsSinceEpoch}';
      final name  = email.split('@').first;

      await _storage.write(key: AppConstants.tokenKey, value: token);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_name', name);
      await prefs.setString('user_email', email);

      state = state.copyWith(
        status: AuthStatus.authenticated,
        token: token,
        userName: name,
        userEmail: email,
        isLoading: false,
      );
      return true;
    } else {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Invalid email or password.',
      );
      return false;
    }
  }

  /// Register — creates account and auto-logs in
  Future<bool> register(String name, String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    await Future.delayed(const Duration(milliseconds: 1500));

    if (name.isNotEmpty && email.contains('@') && password.length >= 6) {
      final token = '${AppConstants.demoToken}_${DateTime.now().millisecondsSinceEpoch}';

      await _storage.write(key: AppConstants.tokenKey, value: token);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_name', name);
      await prefs.setString('user_email', email);

      state = state.copyWith(
        status: AuthStatus.authenticated,
        token: token,
        userName: name,
        userEmail: email,
        isLoading: false,
      );
      return true;
    } else {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Please fill all fields correctly.',
      );
      return false;
    }
  }

  /// Logout — clears token, forces unauthenticated state
  Future<void> logout() async {
    await _storage.delete(key: AppConstants.tokenKey);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_name');
    await prefs.remove('user_email');
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  void clearError() => state = state.copyWith(errorMessage: null);
}

final _secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );
});

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(ref.watch(_secureStorageProvider));
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isAuthenticated;
});
