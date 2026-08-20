import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';

enum AuthStatus { initial, loading, unauthenticated, authenticated, needsBusinessSetup, error }

class AuthState {
  final AuthStatus status;
  final User? user;
  final BusinessProfile? business;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.business,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthStatus? status,
    User? user,
    BusinessProfile? business,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      business: business ?? this.business,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthController(repository);
});

class AuthController extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthController(this._repository) : super(const AuthState()) {
    checkAuthStatus();
  }

  Future<void> checkAuthStatus() async {
    state = state.copyWith(status: AuthStatus.loading);
    try {
      final user = await _repository.getCurrentUser();
      if (user == null) {
        state = state.copyWith(status: AuthStatus.unauthenticated);
        return;
      }

      final business = await _repository.getCurrentBusiness();
      if (business == null) {
        state = state.copyWith(
          status: AuthStatus.needsBusinessSetup,
          user: user,
        );
      } else {
        state = state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          business: business,
        );
      }
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: e.toString(),
      );
    }
  }

  Future<bool> sendOtp(String phoneNumber) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      final success = await _repository.sendOtp(phoneNumber);
      state = state.copyWith(status: AuthStatus.unauthenticated);
      return success;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'Failed to send OTP: $e',
      );
      return false;
    }
  }

  Future<bool> verifyOtp(String phoneNumber, String otp) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      final user = await _repository.verifyOtp(phoneNumber, otp);
      if (user != null) {
        final business = await _repository.getCurrentBusiness();
        if (business == null) {
          state = state.copyWith(status: AuthStatus.needsBusinessSetup, user: user);
        } else {
          state = state.copyWith(status: AuthStatus.authenticated, user: user, business: business);
        }
        return true;
      } else {
        state = state.copyWith(
          status: AuthStatus.unauthenticated,
          errorMessage: 'Invalid OTP. Please try again.',
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'Verification failed: $e',
      );
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String phone,
    required String language,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      final user = await _repository.registerUser(
        name: name,
        phone: phone,
        language: language,
      );
      state = state.copyWith(status: AuthStatus.needsBusinessSetup, user: user);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'Registration failed: $e',
      );
      return false;
    }
  }

  Future<bool> setupBusiness({
    required String businessName,
    required String category,
    String? address,
    String? gstNumber,
  }) async {
    state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
    try {
      final business = await _repository.setupBusiness(
        businessName: businessName,
        category: category,
        address: address,
        gstNumber: gstNumber,
      );
      state = state.copyWith(status: AuthStatus.authenticated, business: business);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'Business setup failed: $e',
      );
      return false;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }
}
