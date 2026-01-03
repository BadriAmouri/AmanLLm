// lib/features/onboarding/services/auth_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/services/cache_service.dart';
import '../../../core/services/token_manager.dart';
import '../../../core/utils/logger.dart';
import '../../../core/models/models.dart';

/// Authentication service for handling user registration and login
class AuthService {
  // ============================================================================
  // REGISTER
  // ============================================================================
  
  /// Register a new user
  /// 
  /// Parameters:
  /// - [fullName]: User's full name (required)
  /// - [email]: User's email (optional)
  /// - [password]: User's password (optional)
  /// - [avatarUrl]: User's avatar URL (optional)
  /// 
  /// Returns an [AuthResponseModel] object containing user data and token
  static Future<AuthResponseModel> register({
    required String fullName,
    String? email,
    String? password,
    String? avatarUrl,
  }) async {
    final startTime = DateTime.now();
    
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.register}');
      
      // Prepare request body
      final Map<String, dynamic> body = {
        'full_name': fullName,
      };
      
      // Add optional fields if provided
      if (email != null && email.isNotEmpty) {
        body['email'] = email;
      }
      if (password != null && password.isNotEmpty) {
        body['password'] = password;
      }
      if (avatarUrl != null && avatarUrl.isNotEmpty) {
        body['avatar_url'] = avatarUrl;
      }
      
      // Log the request
      Logger.apiRequest(
        method: 'POST',
        endpoint: ApiConstants.register,
        url: url.toString(),
        headers: ApiConstants.defaultHeaders,
        body: body,
      );
      
      // Make API request
      final response = await http
          .post(
            url,
            headers: ApiConstants.defaultHeaders,
            body: json.encode(body),
          )
          .timeout(ApiConstants.timeoutDuration);
      
      final duration = DateTime.now().difference(startTime);
      
      // Parse response
      final responseData = json.decode(response.body);
      
      if (response.statusCode == 201) {
        // Success - Log it
        Logger.apiSuccess(
          method: 'POST',
          endpoint: ApiConstants.register,
          statusCode: response.statusCode,
          duration: duration,
          responseData: responseData,
        );
        
        final authResponse = AuthResponseModel.fromJson(responseData);
        
        // Save data to cache
        await _saveUserDataToCache(authResponse);
        
        return authResponse;
      } else {
        // Error - Log it
        Logger.apiError(
          method: 'POST',
          endpoint: ApiConstants.register,
          statusCode: response.statusCode,
          duration: duration,
          errorMessage: responseData['message'] ?? responseData['error'] ?? 'Registration failed',
          responseData: responseData,
        );
        
        throw AuthException(
          message: responseData['message'] ?? responseData['error'] ?? 'Registration failed',
          statusCode: response.statusCode,
        );
      }
    } on http.ClientException catch (e) {
      // Network error - Log it
      Logger.networkError(
        method: 'POST',
        endpoint: ApiConstants.register,
        url: '${ApiConstants.baseUrl}${ApiConstants.register}',
        exception: e,
      );
      
      throw AuthException(
        message: 'Failed to connect to server. Please check your internet connection.',
        statusCode: 0,
      );
    } catch (e) {
      if (e is AuthException) rethrow;
      
      // Unknown error - Log it
      Logger.error('Registration failed with unknown error', e);
      
      throw AuthException(
        message: 'An unexpected error occurred: ${e.toString()}',
        statusCode: 0,
      );
    }
  }
  
  // ============================================================================
  // HELPER METHODS
  // ============================================================================
  
  /// Save user data and token to cache
  static Future<void> _saveUserDataToCache(AuthResponseModel response) async {
    // Save auth token with metadata extraction using TokenManager
    await TokenManager.saveAccessToken(response.token);
    
    // Save user data
    await CacheService.saveUserData(
      userId: response.user.id,
      email: response.user.email,
      name: response.user.fullName,
      avatarUrl: response.user.avatarUrl,
    );
    
    // Set login state
    await CacheService.setLoggedIn(true);
    
    // Mark onboarding as completed
    await CacheService.setHasSeenOnboarding(true);
    
    // Print token info for debugging
    Logger.info('📱 Token saved with metadata');
    TokenManager.printTokenInfo();
  }
}

// ============================================================================
// CUSTOM EXCEPTION
// ============================================================================

/// Custom exception for authentication errors
class AuthException implements Exception {
  final String message;
  final int statusCode;
  
  AuthException({
    required this.message,
    required this.statusCode,
  });
  
  @override
  String toString() => message;
}
