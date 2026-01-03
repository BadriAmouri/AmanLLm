// lib/core/utils/logger.dart

import 'dart:convert';
import 'package:flutter/foundation.dart';

/// Logger utility for API calls and debugging
class Logger {
  Logger._();
  
  // ANSI color codes for console output
  static const String _reset = '\x1B[0m';
  static const String _red = '\x1B[31m';
  static const String _green = '\x1B[32m';
  static const String _yellow = '\x1B[33m';
  static const String _blue = '\x1B[34m';
  static const String _magenta = '\x1B[35m';
  static const String _cyan = '\x1B[36m';
  static const String _white = '\x1B[37m';
  
  // ============================================================================
  // API LOGGING
  // ============================================================================
  
  /// Log API request
  static void apiRequest({
    required String method,
    required String endpoint,
    required String url,
    Map<String, String>? headers,
    dynamic body,
  }) {
    if (!kDebugMode) return;
    
    print('');
    print('$_cyan════════════════════════════════════════════════════════════════════════════════$_reset');
    print('$_cyan📤 OUTGOING API REQUEST$_reset');
    print('$_cyan────────────────────────────────────────────────────────────────────────────────$_reset');
    print('$_blue⏰ Time:$_reset ${DateTime.now().toIso8601String()}');
    print('$_blue🔗 Method:$_reset $method');
    print('$_blue🌐 Endpoint:$_reset $endpoint');
    print('$_blue🌍 Full URL:$_reset $url');
    
    if (headers != null && headers.isNotEmpty) {
      print('$_blue📋 Headers:$_reset');
      headers.forEach((key, value) {
        // Mask sensitive headers
        final displayValue = _maskSensitiveData(key, value);
        print('  $key: $displayValue');
      });
    }
    
    if (body != null) {
      print('$_blue📦 Request Body:$_reset');
      final prettyBody = _formatJson(body);
      print(prettyBody);
    } else {
      print('$_blue📦 Request Body:$_reset None');
    }
    
    print('$_cyan────────────────────────────────────────────────────────────────────────────────$_reset');
  }
  
  /// Log successful API response
  static void apiSuccess({
    required String method,
    required String endpoint,
    required int statusCode,
    required Duration duration,
    dynamic responseData,
  }) {
    if (!kDebugMode) return;
    
    print('$_green────────────────────────────────────────────────────────────────────────────────$_reset');
    print('$_green✅ API SUCCESS$_reset');
    print('$_green────────────────────────────────────────────────────────────────────────────────$_reset');
    print('$_green⏰ Time:$_reset ${DateTime.now().toIso8601String()}');
    print('$_green🔗 Method:$_reset $method');
    print('$_green🌐 Endpoint:$_reset $endpoint');
    print('$_green📊 Status Code:$_reset $statusCode');
    print('$_green⏱️  Duration:$_reset ${duration.inMilliseconds}ms');
    
    if (responseData != null) {
      print('$_green📥 Response Data:$_reset');
      final prettyResponse = _formatJson(responseData);
      print(prettyResponse);
    }
    
    print('$_green════════════════════════════════════════════════════════════════════════════════$_reset');
    print('');
  }
  
  /// Log failed API response
  static void apiError({
    required String method,
    required String endpoint,
    required int statusCode,
    required Duration duration,
    String? errorMessage,
    dynamic responseData,
    dynamic exception,
  }) {
    if (!kDebugMode) return;
    
    print('$_red────────────────────────────────────────────────────────────────────────────────$_reset');
    print('$_red❌ API ERROR$_reset');
    print('$_red────────────────────────────────────────────────────────────────────────────────$_reset');
    print('$_red⏰ Time:$_reset ${DateTime.now().toIso8601String()}');
    print('$_red🔗 Method:$_reset $method');
    print('$_red🌐 Endpoint:$_reset $endpoint');
    print('$_red📊 Status Code:$_reset $statusCode');
    print('$_red⏱️  Duration:$_reset ${duration.inMilliseconds}ms');
    
    if (errorMessage != null) {
      print('$_red💬 Error Message:$_reset $errorMessage');
    }
    
    if (responseData != null) {
      print('$_red📥 Response Data:$_reset');
      final prettyResponse = _formatJson(responseData);
      print(prettyResponse);
    }
    
    if (exception != null) {
      print('$_red🔥 Exception:$_reset $exception');
    }
    
    print('$_red════════════════════════════════════════════════════════════════════════════════$_reset');
    print('');
  }
  
  /// Log network/connection errors
  static void networkError({
    required String method,
    required String endpoint,
    required String url,
    required dynamic exception,
  }) {
    if (!kDebugMode) return;
    
    print('');
    print('$_red════════════════════════════════════════════════════════════════════════════════$_reset');
    print('$_red🔌 NETWORK ERROR$_reset');
    print('$_red────────────────────────────────────────────────────────────────────────────────$_reset');
    print('$_red⏰ Time:$_reset ${DateTime.now().toIso8601String()}');
    print('$_red🔗 Method:$_reset $method');
    print('$_red🌐 Endpoint:$_reset $endpoint');
    print('$_red🌍 Full URL:$_reset $url');
    print('$_red💥 Exception:$_reset $exception');
    print('$_red────────────────────────────────────────────────────────────────────────────────$_reset');
    print('$_yellow💡 Troubleshooting Tips:$_reset');
    print('  • Check if backend server is running');
    print('  • Verify the base URL in ApiConstants');
    print('  • Ensure network connectivity');
    print('  • Check firewall/proxy settings');
    print('$_red════════════════════════════════════════════════════════════════════════════════$_reset');
    print('');
  }
  
  // ============================================================================
  // GENERAL LOGGING
  // ============================================================================
  
  /// Log debug information
  static void debug(String message, [dynamic data]) {
    if (!kDebugMode) return;
    print('$_cyan🐛 DEBUG:$_reset $message');
    if (data != null) {
      print('   Data: ${_formatJson(data)}');
    }
  }
  
  /// Log info message
  static void info(String message, [dynamic data]) {
    if (!kDebugMode) return;
    print('$_blue ℹ️ INFO:$_reset $message');
    if (data != null) {
      print('   Data: ${_formatJson(data)}');
    }
  }
  
  /// Log warning message
  static void warning(String message, [dynamic data]) {
    if (!kDebugMode) return;
    print('$_yellow⚠️  WARNING:$_reset $message');
    if (data != null) {
      print('   Data: ${_formatJson(data)}');
    }
  }
  
  /// Log error message
  static void error(String message, [dynamic error, StackTrace? stackTrace]) {
    if (!kDebugMode) return;
    print('$_red❌ ERROR:$_reset $message');
    if (error != null) {
      print('   Error: $error');
    }
    if (stackTrace != null) {
      print('   Stack Trace:\n$stackTrace');
    }
  }
  
  /// Log success message
  static void success(String message, [dynamic data]) {
    if (!kDebugMode) return;
    print('$_green✅ SUCCESS:$_reset $message');
    if (data != null) {
      print('   Data: ${_formatJson(data)}');
    }
  }
  
  // ============================================================================
  // HELPER METHODS
  // ============================================================================
  
  /// Format JSON for pretty printing
  static String _formatJson(dynamic data) {
    try {
      if (data is String) {
        // Try to parse if it's a JSON string
        try {
          final decoded = json.decode(data);
          return const JsonEncoder.withIndent('  ').convert(decoded);
        } catch (_) {
          return data;
        }
      } else if (data is Map || data is List) {
        return const JsonEncoder.withIndent('  ').convert(data);
      } else {
        return data.toString();
      }
    } catch (e) {
      return data.toString();
    }
  }
  
  /// Mask sensitive data in headers and body
  static String _maskSensitiveData(String key, String value) {
    final lowerKey = key.toLowerCase();
    
    // List of sensitive keys to mask
    const sensitiveKeys = [
      'authorization',
      'token',
      'password',
      'secret',
      'api-key',
      'apikey',
      'auth',
    ];
    
    // Check if key contains any sensitive keyword
    for (final sensitiveKey in sensitiveKeys) {
      if (lowerKey.contains(sensitiveKey)) {
        // Show first 10 chars, mask the rest
        if (value.length > 10) {
          return '${value.substring(0, 10)}${'*' * (value.length - 10)}';
        }
        return '*' * value.length;
      }
    }
    
    return value;
  }
}
