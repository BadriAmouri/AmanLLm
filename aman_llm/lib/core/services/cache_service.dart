// lib/core/services/cache_service.dart

import 'package:shared_preferences/shared_preferences.dart';

/// Service for managing local cache using SharedPreferences
class CacheService {
  CacheService._();
  
  static SharedPreferences? _preferences;
  
  // ============================================================================
  // INITIALIZATION
  // ============================================================================
  
  /// Initialize the cache service
  static Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
  }
  
  /// Get the SharedPreferences instance
  static SharedPreferences get instance {
    if (_preferences == null) {
      throw Exception('CacheService not initialized. Call CacheService.init() first.');
    }
    return _preferences!;
  }
  
  // ============================================================================
  // CACHE KEYS
  // ============================================================================
  
  static const String _keyAuthToken = 'auth_token';
  static const String _keyUserId = 'user_id';
  static const String _keyUserEmail = 'user_email';
  static const String _keyUserName = 'user_name';
  static const String _keyUserAvatar = 'user_avatar';
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyHasSeenOnboarding = 'has_seen_onboarding';
  static const String _keyIsFirstTime = 'is_first_time';
  
  // ============================================================================
  // AUTHENTICATION DATA
  // ============================================================================
  
  /// Save authentication token
  static Future<bool> saveAuthToken(String token) async {
    return await instance.setString(_keyAuthToken, token);
  }
  
  /// Get authentication token
  static String? getAuthToken() {
    return instance.getString(_keyAuthToken);
  }
  
  /// Remove authentication token
  static Future<bool> removeAuthToken() async {
    return await instance.remove(_keyAuthToken);
  }
  
  /// Check if user has valid auth token
  static bool hasAuthToken() {
    return getAuthToken() != null;
  }
  
  // ============================================================================
  // USER DATA
  // ============================================================================
  
  /// Save user ID
  static Future<bool> saveUserId(String userId) async {
    return await instance.setString(_keyUserId, userId);
  }
  
  /// Get user ID
  static String? getUserId() {
    return instance.getString(_keyUserId);
  }
  
  /// Save user email
  static Future<bool> saveUserEmail(String email) async {
    return await instance.setString(_keyUserEmail, email);
  }
  
  /// Get user email
  static String? getUserEmail() {
    return instance.getString(_keyUserEmail);
  }
  
  /// Save user name
  static Future<bool> saveUserName(String name) async {
    return await instance.setString(_keyUserName, name);
  }
  
  /// Get user name
  static String? getUserName() {
    return instance.getString(_keyUserName);
  }
  
  /// Save user avatar URL
  static Future<bool> saveUserAvatar(String avatarUrl) async {
    return await instance.setString(_keyUserAvatar, avatarUrl);
  }
  
  /// Get user avatar URL
  static String? getUserAvatar() {
    return instance.getString(_keyUserAvatar);
  }
  
  /// Save complete user data
  static Future<void> saveUserData({
    required String userId,
    String? email,
    required String name,
    String? avatarUrl,
  }) async {
    await saveUserId(userId);
    if (email != null) await saveUserEmail(email);
    await saveUserName(name);
    if (avatarUrl != null) await saveUserAvatar(avatarUrl);
  }
  
  // ============================================================================
  // LOGIN STATE
  // ============================================================================
  
  /// Set login state
  static Future<bool> setLoggedIn(bool value) async {
    return await instance.setBool(_keyIsLoggedIn, value);
  }
  
  /// Check if user is logged in
  static bool isLoggedIn() {
    return instance.getBool(_keyIsLoggedIn) ?? false;
  }
  
  // ============================================================================
  // ONBOARDING STATE
  // ============================================================================
  
  /// Set onboarding completion state
  static Future<bool> setHasSeenOnboarding(bool value) async {
    return await instance.setBool(_keyHasSeenOnboarding, value);
  }
  
  /// Check if user has seen onboarding
  static bool hasSeenOnboarding() {
    return instance.getBool(_keyHasSeenOnboarding) ?? false;
  }
  
  // ============================================================================
  // FIRST TIME USER STATE
  // ============================================================================
  
  /// Set first time user state (profile setup completed)
  /// When set to true, user will be redirected to chat screen on app launch
  static Future<bool> setIsFirstTime(bool value) async {
    return await instance.setBool(_keyIsFirstTime, value);
  }
  
  /// Check if user has completed profile setup
  /// Returns true if profile setup is done and user should go directly to chat
  static bool isFirstTime() {
    return instance.getBool(_keyIsFirstTime) ?? false;
  }
  
  // ============================================================================
  // CLEAR DATA
  // ============================================================================
  
  /// Clear all user data (logout)
  static Future<void> clearUserData() async {
    await removeAuthToken();
    await instance.remove(_keyUserId);
    await instance.remove(_keyUserEmail);
    await instance.remove(_keyUserName);
    await instance.remove(_keyUserAvatar);
    await setLoggedIn(false);
  }
  
  /// Clear all cache data
  static Future<bool> clearAll() async {
    return await instance.clear();
  }
}
