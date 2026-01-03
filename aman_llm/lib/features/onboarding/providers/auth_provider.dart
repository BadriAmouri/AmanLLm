// lib/features/onboarding/providers/auth_provider.dart

import 'package:flutter/foundation.dart';
import '../../../core/models/models.dart';
import '../../../core/services/cache_service.dart';
import '../../../core/utils/logger.dart';
import '../services/auth_service.dart';

/// Provider for managing authentication state
class AuthProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  UserModel? _user;
  String? _token;
  
  // ============================================================================
  // GETTERS
  // ============================================================================
  
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  UserModel? get user => _user;
  String? get token => _token;
  bool get isAuthenticated => _token != null && _user != null;
  
  // ============================================================================
  // REGISTER
  // ============================================================================
  
  /// Register a new user
  Future<bool> register({
    required String fullName,
    String? email,
    String? password,
    String? avatarUrl,
  }) async {
    _setLoading(true);
    _clearError();
    
    try {
      final response = await AuthService.register(
        fullName: fullName,
        email: email,
        password: password,
        avatarUrl: avatarUrl,
      );
      
      _user = response.user;
      _token = response.token;
      
      // Save to cache
      await _saveToCache(response.user, response.token);
      
      _setLoading(false);
      notifyListeners();
      
      return true;
    } on AuthException catch (e) {
      _setError(e.message);
      _setLoading(false);
      return false;
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  
  // ============================================================================
  // LOAD FROM CACHE
  // ============================================================================
  
  /// Load user data from cache
  Future<void> loadUserFromCache() async {
    final userId = CacheService.getUserId();
    final userName = CacheService.getUserName();
    final userEmail = CacheService.getUserEmail();
    final userAvatar = CacheService.getUserAvatar();
    final token = CacheService.getAuthToken();
    
    Logger.info('Loading user from cache...');
    Logger.debug('User ID: $userId');
    Logger.debug('User Name: $userName');
    Logger.debug('User Email: $userEmail');
    Logger.debug('User Avatar: $userAvatar');
    Logger.debug('Token exists: ${token != null}');
    
    if (userId != null && userName != null) {
      _user = UserModel(
        id: userId,
        fullName: userName,
        email: userEmail,
        avatarUrl: userAvatar,
        createdAt: DateTime.now(), // We don't cache this, so use current time
      );
      _token = token;
      Logger.success('User loaded from cache: ${_user?.fullName}');
      notifyListeners();
    } else {
      Logger.warning('No user data found in cache');
    }
  }
  
  /// Save user data to cache
  Future<void> _saveToCache(UserModel user, String token) async {
    await CacheService.saveAuthToken(token);
    await CacheService.saveUserData(
      userId: user.id,
      email: user.email,
      name: user.fullName,
      avatarUrl: user.avatarUrl,
    );
    await CacheService.setLoggedIn(true);
    await CacheService.setIsFirstTime(true); // Mark that profile setup is complete
    Logger.success('User data saved to cache with is_first flag set to true');
  }
  
  // ============================================================================
  // HELPER METHODS
  // ============================================================================
  
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
  
  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }
  
  void _clearError() {
    _errorMessage = null;
  }
  
  /// Clear all auth data
  Future<void> clearAuth() async {
    _user = null;
    _token = null;
    _errorMessage = null;
    _isLoading = false;
    await CacheService.clearUserData();
    notifyListeners();
  }
}
