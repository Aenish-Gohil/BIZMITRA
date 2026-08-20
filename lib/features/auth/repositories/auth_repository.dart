import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/services/local_storage_service.dart';
import '../models/user_model.dart';

abstract class AuthRepository {
  Future<bool> sendOtp(String phoneNumber);
  Future<User?> verifyOtp(String phoneNumber, String otp);
  Future<User> registerUser({
    required String name,
    required String phone,
    required String language,
  });
  Future<BusinessProfile> setupBusiness({
    required String businessName,
    required String category,
    String? address,
    String? gstNumber,
  });
  Future<User?> getCurrentUser();
  Future<BusinessProfile?> getCurrentBusiness();
  Future<void> logout();
}

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final storage = ref.watch(localStorageServiceProvider);
  return MockAuthRepository(storage);
});

class MockAuthRepository implements AuthRepository {
  final LocalStorageService _storage;

  MockAuthRepository(this._storage);

  @override
  Future<bool> sendOtp(String phoneNumber) async {
    // Simulate network latency
    await Future.delayed(const Duration(milliseconds: 600));
    return true;
  }

  @override
  Future<User?> verifyOtp(String phoneNumber, String otp) async {
    await Future.delayed(const Duration(milliseconds: 700));
    // For demo/offline: any 6 digit OTP or '123456' succeeds
    final existingUserJson = _storage.getString(AppConstants.keyUser);
    if (existingUserJson != null) {
      final user = User.fromJson(existingUserJson);
      await _storage.setAuthToken('mock_jwt_token_${user.id}');
      return user;
    }

    // Default mock user for testing if no user found
    final user = User(
      id: 'usr_001',
      name: 'Ramesh Patel',
      phone: phoneNumber,
      language: _storage.getSelectedLanguage(),
    );
    await _storage.setString(AppConstants.keyUser, user.toJson());
    await _storage.setAuthToken('mock_jwt_token_${user.id}');
    return user;
  }

  @override
  Future<User> registerUser({
    required String name,
    required String phone,
    required String language,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final user = User(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      phone: phone,
      language: language,
    );
    await _storage.setString(AppConstants.keyUser, user.toJson());
    await _storage.setSelectedLanguage(language);
    await _storage.setAuthToken('mock_jwt_token_${user.id}');
    return user;
  }

  @override
  Future<BusinessProfile> setupBusiness({
    required String businessName,
    required String category,
    String? address,
    String? gstNumber,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final business = BusinessProfile(
      id: 'biz_${DateTime.now().millisecondsSinceEpoch}',
      businessName: businessName,
      category: category,
      address: address,
      gstNumber: gstNumber,
    );
    await _storage.setString(AppConstants.keyBusiness, business.toJson());
    await _storage.setOnboardingComplete(true);
    return business;
  }

  @override
  Future<User?> getCurrentUser() async {
    final userJson = _storage.getString(AppConstants.keyUser);
    if (userJson != null) {
      try {
        return User.fromJson(userJson);
      } catch (_) {}
    }
    return null;
  }

  @override
  Future<BusinessProfile?> getCurrentBusiness() async {
    final bizJson = _storage.getString(AppConstants.keyBusiness);
    if (bizJson != null) {
      try {
        return BusinessProfile.fromJson(bizJson);
      } catch (_) {}
    }
    return null;
  }

  @override
  Future<void> logout() async {
    await _storage.clearAuthToken();
    await _storage.remove(AppConstants.keyUser);
    await _storage.remove(AppConstants.keyBusiness);
  }
}
