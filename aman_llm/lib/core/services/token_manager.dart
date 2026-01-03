// lib/core/services/token_manager.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../utils/logger.dart';
import 'cache_service.dart';

/// Comprehensive JWT Token Management Service
/// 
/// Handles:
/// - Token storage and retrieval
/// - Token validation and expiration checking
/// - Automatic token refresh
/// - Token cleanup
class TokenManager {
  TokenManager._();

  // Cache keys
  static const String _keyAccessToken = 'auth_token';
  static const String _keyRefreshToken = 'refresh_token';
  static const String _keyTokenExpiry = 'token_expiry';
  static const String _keyTokenIssuedAt = 'token_issued_at';

  // Token expiration buffer (refresh 5 minutes before expiry)
  static const Duration _expirationBuffer = Duration(minutes: 5);

  // ============================================================================
  // TOKEN STORAGE
  // ============================================================================

  /// Save access token and its metadata
  /// 
  /// Automatically extracts expiration time from JWT payload
  static Future<bool> saveAccessToken(String token) async {
    try {
      // Extract token metadata
      final tokenData = _parseJwtToken(token);
      final expiryTime = tokenData['exp'] as int?;
      final issuedAt = tokenData['iat'] as int?;

      // Save token
      await CacheService.saveAuthToken(token);

      // Save metadata
      if (expiryTime != null) {
        await CacheService.instance.setInt(_keyTokenExpiry, expiryTime);
      }
      if (issuedAt != null) {
        await CacheService.instance.setInt(_keyTokenIssuedAt, issuedAt);
      }

      Logger.success('✅ Access token saved successfully');
      Logger.debug('Token expires at: ${_formatTimestamp(expiryTime)}');
      Logger.debug('Token issued at: ${_formatTimestamp(issuedAt)}');

      return true;
    } catch (e) {
      Logger.error('❌ Failed to save access token: $e');
      return false;
    }
  }

  /// Save refresh token (for future implementation)
  static Future<bool> saveRefreshToken(String token) async {
    try {
      await CacheService.instance.setString(_keyRefreshToken, token);
      Logger.success('✅ Refresh token saved successfully');
      return true;
    } catch (e) {
      Logger.error('❌ Failed to save refresh token: $e');
      return false;
    }
  }

  /// Save both access and refresh tokens
  static Future<bool> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    final accessSaved = await saveAccessToken(accessToken);
    final refreshSaved = refreshToken != null
        ? await saveRefreshToken(refreshToken)
        : true;

    return accessSaved && refreshSaved;
  }

  // ============================================================================
  // TOKEN RETRIEVAL
  // ============================================================================

  /// Get access token from cache
  static String? getAccessToken() {
    return CacheService.getAuthToken();
  }

  /// Get refresh token from cache
  static String? getRefreshToken() {
    return CacheService.instance.getString(_keyRefreshToken);
  }

  /// Get token expiry timestamp
  static int? getTokenExpiry() {
    return CacheService.instance.getInt(_keyTokenExpiry);
  }

  /// Get token issued at timestamp
  static int? getTokenIssuedAt() {
    return CacheService.instance.getInt(_keyTokenIssuedAt);
  }

  // ============================================================================
  // TOKEN VALIDATION
  // ============================================================================

  /// Check if access token exists
  static bool hasAccessToken() {
    return getAccessToken() != null;
  }

  /// Check if access token is valid (exists and not expired)
  static bool isAccessTokenValid() {
    final token = getAccessToken();
    if (token == null) return false;

    return !isTokenExpired();
  }

  /// Check if token is expired
  static bool isTokenExpired() {
    final expiryTimestamp = getTokenExpiry();
    if (expiryTimestamp == null) {
      // If no expiry info, assume token is valid
      Logger.warning('⚠️ No expiry timestamp found for token');
      return false;
    }

    final expiryTime = DateTime.fromMillisecondsSinceEpoch(
      expiryTimestamp * 1000,
    );
    final now = DateTime.now();

    final isExpired = now.isAfter(expiryTime);

    if (isExpired) {
      Logger.warning('⚠️ Token expired at: ${expiryTime.toString()}');
    }

    return isExpired;
  }

  /// Check if token needs refresh (expires within buffer time)
  static bool needsRefresh() {
    final expiryTimestamp = getTokenExpiry();
    if (expiryTimestamp == null) return false;

    final expiryTime = DateTime.fromMillisecondsSinceEpoch(
      expiryTimestamp * 1000,
    );
    final now = DateTime.now();
    final refreshTime = expiryTime.subtract(_expirationBuffer);

    final needsRefresh = now.isAfter(refreshTime);

    if (needsRefresh) {
      Logger.info('🔄 Token needs refresh (expires in less than 5 minutes)');
    }

    return needsRefresh;
  }

  /// Get remaining time until token expiration
  static Duration? getTimeUntilExpiry() {
    final expiryTimestamp = getTokenExpiry();
    if (expiryTimestamp == null) return null;

    final expiryTime = DateTime.fromMillisecondsSinceEpoch(
      expiryTimestamp * 1000,
    );
    final now = DateTime.now();

    return expiryTime.difference(now);
  }

  // ============================================================================
  // TOKEN REFRESH
  // ============================================================================

  /// Refresh access token using refresh token
  /// 
  /// Returns new access token if successful, null otherwise
  static Future<String?> refreshAccessToken() async {
    final refreshToken = getRefreshToken();
    if (refreshToken == null) {
      Logger.warning('⚠️ No refresh token available');
      return null;
    }

    final startTime = DateTime.now();

    try {
      final url = Uri.parse(
        '${ApiConstants.baseUrl}${ApiConstants.refreshToken}',
      );

      Logger.apiRequest(
        method: 'POST',
        endpoint: ApiConstants.refreshToken,
        url: url.toString(),
        headers: ApiConstants.defaultHeaders,
        body: {'refresh_token': refreshToken},
      );

      final response = await http
          .post(
            url,
            headers: ApiConstants.defaultHeaders,
            body: json.encode({'refresh_token': refreshToken}),
          )
          .timeout(ApiConstants.timeoutDuration);

      final duration = DateTime.now().difference(startTime);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final newAccessToken = data['access_token'] as String?;

        if (newAccessToken != null) {
          Logger.apiSuccess(
            method: 'POST',
            endpoint: ApiConstants.refreshToken,
            statusCode: response.statusCode,
            duration: duration,
            responseData: data,
          );

          await saveAccessToken(newAccessToken);

          // Update refresh token if provided
          final newRefreshToken = data['refresh_token'] as String?;
          if (newRefreshToken != null) {
            await saveRefreshToken(newRefreshToken);
          }

          return newAccessToken;
        }
      } else {
        final errorData = json.decode(response.body);
        Logger.apiError(
          method: 'POST',
          endpoint: ApiConstants.refreshToken,
          statusCode: response.statusCode,
          duration: duration,
          errorMessage: errorData['message'] ?? 'Token refresh failed',
          responseData: errorData,
        );
      }
    } catch (e) {
      Logger.networkError(
        method: 'POST',
        endpoint: ApiConstants.refreshToken,
        url: '${ApiConstants.baseUrl}${ApiConstants.refreshToken}',
        exception: e,
      );
    }

    return null;
  }

  /// Auto-refresh token if needed
  /// 
  /// Returns true if token is valid or successfully refreshed
  static Future<bool> ensureValidToken() async {
    if (isAccessTokenValid()) {
      if (needsRefresh()) {
        Logger.info('🔄 Auto-refreshing token...');
        final newToken = await refreshAccessToken();
        return newToken != null;
      }
      return true;
    }

    // Token is invalid or expired, try to refresh
    if (hasAccessToken() && getRefreshToken() != null) {
      Logger.info('🔄 Token expired, attempting refresh...');
      final newToken = await refreshAccessToken();
      return newToken != null;
    }

    Logger.error('❌ No valid token and cannot refresh');
    return false;
  }

  // ============================================================================
  // TOKEN PARSING
  // ============================================================================

  /// Parse JWT token and extract payload
  static Map<String, dynamic> _parseJwtToken(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) {
        throw const FormatException('Invalid JWT token format');
      }

      // Decode payload (second part)
      final payload = parts[1];
      final normalized = base64Url.normalize(payload);
      final decoded = utf8.decode(base64Url.decode(normalized));
      final payloadMap = json.decode(decoded) as Map<String, dynamic>;

      return payloadMap;
    } catch (e) {
      Logger.error('❌ Failed to parse JWT token: $e');
      return {};
    }
  }

  /// Get token payload
  static Map<String, dynamic>? getTokenPayload() {
    final token = getAccessToken();
    if (token == null) return null;

    return _parseJwtToken(token);
  }

  /// Get user ID from token
  static String? getUserIdFromToken() {
    final payload = getTokenPayload();
    return payload?['id'] as String? ?? payload?['user_id'] as String?;
  }

  /// Get user email from token
  static String? getUserEmailFromToken() {
    final payload = getTokenPayload();
    return payload?['email'] as String?;
  }

  // ============================================================================
  // TOKEN CLEANUP
  // ============================================================================

  /// Clear access token
  static Future<bool> clearAccessToken() async {
    try {
      await CacheService.removeAuthToken();
      await CacheService.instance.remove(_keyTokenExpiry);
      await CacheService.instance.remove(_keyTokenIssuedAt);
      Logger.success('✅ Access token cleared');
      return true;
    } catch (e) {
      Logger.error('❌ Failed to clear access token: $e');
      return false;
    }
  }

  /// Clear refresh token
  static Future<bool> clearRefreshToken() async {
    try {
      await CacheService.instance.remove(_keyRefreshToken);
      Logger.success('✅ Refresh token cleared');
      return true;
    } catch (e) {
      Logger.error('❌ Failed to clear refresh token: $e');
      return false;
    }
  }

  /// Clear all tokens
  static Future<bool> clearAllTokens() async {
    final accessCleared = await clearAccessToken();
    final refreshCleared = await clearRefreshToken();
    return accessCleared && refreshCleared;
  }

  // ============================================================================
  // TOKEN INFO
  // ============================================================================

  /// Get comprehensive token information
  static Map<String, dynamic> getTokenInfo() {
    final token = getAccessToken();
    final refreshToken = getRefreshToken();
    final expiry = getTokenExpiry();
    final issuedAt = getTokenIssuedAt();
    final payload = getTokenPayload();

    return {
      'has_access_token': token != null,
      'has_refresh_token': refreshToken != null,
      'is_valid': isAccessTokenValid(),
      'is_expired': isTokenExpired(),
      'needs_refresh': needsRefresh(),
      'time_until_expiry': getTimeUntilExpiry()?.toString(),
      'expiry_timestamp': expiry,
      'expiry_date': _formatTimestamp(expiry),
      'issued_at_timestamp': issuedAt,
      'issued_at_date': _formatTimestamp(issuedAt),
      'user_id': getUserIdFromToken(),
      'user_email': getUserEmailFromToken(),
      'payload': payload,
    };
  }

  /// Print token information to console
  static void printTokenInfo() {
    final info = getTokenInfo();

    Logger.info('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    Logger.info('📱 TOKEN INFORMATION');
    Logger.info('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    Logger.info('Has Access Token: ${info['has_access_token']}');
    Logger.info('Has Refresh Token: ${info['has_refresh_token']}');
    Logger.info('Is Valid: ${info['is_valid']}');
    Logger.info('Is Expired: ${info['is_expired']}');
    Logger.info('Needs Refresh: ${info['needs_refresh']}');
    Logger.info('Time Until Expiry: ${info['time_until_expiry'] ?? 'N/A'}');
    Logger.info('Expires At: ${info['expiry_date'] ?? 'N/A'}');
    Logger.info('Issued At: ${info['issued_at_date'] ?? 'N/A'}');
    Logger.info('User ID: ${info['user_id'] ?? 'N/A'}');
    Logger.info('User Email: ${info['user_email'] ?? 'N/A'}');
    Logger.info('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
  }

  // ============================================================================
  // HELPER METHODS
  // ============================================================================

  /// Format Unix timestamp to readable date string
  static String? _formatTimestamp(int? timestamp) {
    if (timestamp == null) return null;

    final dateTime = DateTime.fromMillisecondsSinceEpoch(
      timestamp * 1000,
    );

    return dateTime.toString();
  }

  /// Check if token is about to expire (within 1 hour)
  static bool isTokenExpiringSoon({Duration threshold = const Duration(hours: 1)}) {
    final timeUntilExpiry = getTimeUntilExpiry();
    if (timeUntilExpiry == null) return false;

    return timeUntilExpiry < threshold;
  }

  /// Get token age (time since issuance)
  static Duration? getTokenAge() {
    final issuedAt = getTokenIssuedAt();
    if (issuedAt == null) return null;

    final issuedTime = DateTime.fromMillisecondsSinceEpoch(
      issuedAt * 1000,
    );
    final now = DateTime.now();

    return now.difference(issuedTime);
  }
}
