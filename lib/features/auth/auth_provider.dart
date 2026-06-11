import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/api/api_client.dart';
import '../../core/api/api_provider.dart';
import '../../core/cache/hive_storage.dart';

class AuthState {
  final bool isLoading;
  final String? token;
  final Map<String, dynamic>? user;
  final String? errorMessage;

  AuthState({
    this.isLoading = false,
    this.token,
    this.user,
    this.errorMessage,
  });

  AuthState copyWith({
    bool? isLoading,
    String? token,
    Map<String, dynamic>? user,
    String? errorMessage,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      token: token ?? this.token,
      user: user ?? this.user,
      errorMessage: errorMessage,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final ApiClient _apiClient;

  AuthNotifier(this._apiClient) : super(AuthState()) {
    _loadSession();
  }

  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final cachedToken = prefs.getString('auth_token');
    final cachedUser = HiveStorage.get('cached_user');
    
    if (cachedToken != null && cachedUser != null) {
      state = AuthState(
        token: cachedToken,
        user: Map<String, dynamic>.from(cachedUser),
      );
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final res = await _apiClient.post('/auth/login', data: {
        'email': email,
        'password': password,
      });

      if (res.data['success'] == true) {
        final token = res.data['token'];
        final user = res.data['user'];

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
        await HiveStorage.put('cached_user', user);

        state = AuthState(token: token, user: user);
        return true;
      } else {
        state = state.copyWith(isLoading: false, errorMessage: res.data['message']);
        return false;
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'Failed to connect. Please check credentials or backend.');
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final res = await _apiClient.post('/auth/register', data: {
        'name': name,
        'email': email,
        'password': password,
      });

      if (res.data['success'] == true) {
        final token = res.data['token'];
        final user = res.data['user'];

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', token);
        await HiveStorage.put('cached_user', user);

        state = AuthState(token: token, user: user);
        return true;
      } else {
        state = state.copyWith(isLoading: false, errorMessage: res.data['message']);
        return false;
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: 'Registration failed. Try again.');
      return false;
    }
  }

  Future<void> updateSettings({bool? darkMode, bool? notificationsEnabled}) async {
    if (state.user == null) return;
    try {
      final data = <String, dynamic>{};
      if (darkMode != null) data['darkMode'] = darkMode;
      if (notificationsEnabled != null) data['notificationsEnabled'] = notificationsEnabled;

      final res = await _apiClient.put('/auth/settings', data: data);
      if (res.data['success'] == true) {
        final updatedUser = res.data['user'];
        await HiveStorage.put('cached_user', updatedUser);
        state = state.copyWith(user: updatedUser);
      }
    } catch (_) {
      // Offline fallback
      final currentSettings = Map<String, dynamic>.from(state.user!['settings'] ?? {});
      if (darkMode != null) currentSettings['darkMode'] = darkMode;
      if (notificationsEnabled != null) currentSettings['notificationsEnabled'] = notificationsEnabled;
      
      final updatedUser = Map<String, dynamic>.from(state.user!)..['settings'] = currentSettings;
      await HiveStorage.put('cached_user', updatedUser);
      state = state.copyWith(user: updatedUser);
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await HiveStorage.clearAll();
    state = AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final client = ref.watch(apiClientProvider);
  return AuthNotifier(client);
});
