// lib/core/constants/api_constants.dart

import 'dart:io';

/// API configuration and endpoint constants
class ApiConstants {
  ApiConstants._();

  // ============================================================================
  // BASE URL
  // ============================================================================
  
  /// Get base URL based on platform
  /// 
  /// Platform-specific URLs:
  /// - Android Emulator: 10.0.2.2 (localhost alias)
  /// - iOS Simulator: localhost
  /// - Physical Device: Your computer's IP address
  static String get baseUrl {
    if (Platform.isAndroid) {
      // Android emulator
      return 'https://aman-l-lm-backend.vercel.app';
    } else if (Platform.isIOS) {
      // iOS simulator
      return 'https://aman-l-lm-backend.vercel.app';
    } else {
      // Fallback
      return 'https://aman-l-lm-backend.vercel.app';
    }
  }
  
  /// For physical devices, uncomment and use your computer's IP
  /// Find your IP: 
  /// - macOS: ifconfig | grep "inet " | grep -v 127.0.0.1
  /// - Windows: ipconfig
  /// - Linux: ip addr show
  // static const String baseUrl = 'http://192.168.1.100:3000'; // Replace with your IP
  
  // ============================================================================
  // API ENDPOINTS
  // ============================================================================
  
  /// Authentication endpoints
  static const String register = '/api/auth/register';
  static const String login = '/api/auth/login';
  static const String logout = '/api/auth/logout';
  static const String refreshToken = '/api/auth/refresh';
  
  /// User endpoints
  static const String userProfile = '/api/user/profile';
  static const String updateProfile = '/api/user/update';
  
  /// Chat endpoints
  static const String createChat = '/api/chats';
  static const String getAllChats = '/api/chats/with-count';
  static const String getChatById = '/api/chats'; // + /{chatId}
  static const String deleteChat = '/api/chats'; // + /{chatId}
  
  /// Message endpoints
  static const String sendMessageEndpoint = '/api/messages';
  static const String getMessages = '/api/messages/chat'; // + /{chatId}
  static const String getLastMessage = '/api/messages/chat'; // + /{chatId}/last
  static const String getMessageCount = '/api/messages/chat'; // + /{chatId}/count
  static const String deleteMessage = '/api/messages'; // + /{messageId}
  
  // ============================================================================
  // HEADERS
  // ============================================================================
  
  /// Default headers for API requests
  static Map<String, String> get defaultHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };
  
  /// Headers with authentication token
  static Map<String, String> authHeaders(String token) => {
    ...defaultHeaders,
    'Authorization': 'Bearer $token',
  };
  
  // ============================================================================
  // TIMEOUT
  // ============================================================================
  
  /// Request timeout duration
  static const Duration timeoutDuration = Duration(seconds: 30);
}
