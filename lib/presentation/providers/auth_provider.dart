import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../../data/models/user.dart';
import '../../services/api/api_service.dart';
import '../../core/constants/app_constants.dart';

// Auth State
class AuthState {
  final User? user;
  final bool isLoading;
  final String? error;
  final bool isAuthenticated;

  const AuthState({
    this.user,
    this.isLoading = false,
    this.error,
    this.isAuthenticated = false,
  });

  AuthState copyWith({
    User? user,
    bool? isLoading,
    String? error,
    bool? isAuthenticated,
  }) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }

  bool get isScholar => user?.isScholar ?? false;
  bool get isUser => user?.isUser ?? false;
  bool get isAdmin => user?.isAdmin ?? false;
}

// Auth Provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState()) {
    _loadUser();
  }

  final ApiService _apiService = ApiService();

  Future<void> _loadUser() async {
    state = state.copyWith(isLoading: true);
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(AppConstants.userCacheKey);
      
      if (userJson != null && userJson.isNotEmpty) {
        try {
          // Parse user from stored JSON
          final userMap = json.decode(userJson) as Map<String, dynamic>;
          final user = User.fromJson(userMap);
          
          // Restore authentication state
          state = state.copyWith(
            user: user,
            isLoading: false,
            isAuthenticated: true,
            error: null,
          );
        } catch (e) {
          // If JSON parsing fails, clear corrupted data
          await prefs.remove(AppConstants.userCacheKey);
          state = state.copyWith(
            isLoading: false,
            isAuthenticated: false,
            error: null,
          );
        }
      } else {
        // No stored user data
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: false,
          error: null,
        );
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
        isAuthenticated: false,
      );
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final user = await _apiService.login(email, password);
      
      // Store user data
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.userCacheKey, json.encode(user.toJson()));
      
      state = state.copyWith(
        user: user,
        isLoading: false,
        isAuthenticated: true,
        error: null,
      );
      
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
        isAuthenticated: false,
      );
      return false;
    }
  }

  Future<bool> signup(String email, String password, String fullName, {String role = 'user'}) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final user = await _apiService.signup(email, password, fullName, role: role);
      
      // Store user data
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.userCacheKey, json.encode(user.toJson()));
      
      state = state.copyWith(
        user: user,
        isLoading: false,
        isAuthenticated: true,
        error: null,
      );
      
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
        isAuthenticated: false,
      );
      return false;
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);
    
    try {
      await _apiService.logout();
      
      // Clear stored user data
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.userCacheKey);
      
      state = const AuthState();
    } catch (e) {
      // Even if logout fails on server, clear local data
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.userCacheKey);
      
      state = const AuthState();
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  Future<void> refreshUser() async {
    if (state.user != null) {
      // Refresh user data from server
      // This would need implementation based on your API
      _loadUser();
    }
  }
}


