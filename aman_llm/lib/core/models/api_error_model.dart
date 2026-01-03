// lib/core/models/api_error_model.dart

import 'dart:convert';

/// Model for API error responses
class ApiErrorModel {
  final String message;
  final int statusCode;
  final String? errorCode;
  final Map<String, dynamic>? details;
  final DateTime timestamp;

  ApiErrorModel({
    required this.message,
    required this.statusCode,
    this.errorCode,
    this.details,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  // ============================================================================
  // FACTORY CONSTRUCTORS
  // ============================================================================

  /// Create ApiErrorModel from JSON
  factory ApiErrorModel.fromJson(Map<String, dynamic> json, int statusCode) {
    return ApiErrorModel(
      message: json['message'] as String? ??
          json['error'] as String? ??
          'An error occurred',
      statusCode: statusCode,
      errorCode: json['error_code'] as String? ?? json['code'] as String?,
      details: json['details'] as Map<String, dynamic>?,
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : null,
    );
  }

  /// Create ApiErrorModel from JSON string
  factory ApiErrorModel.fromJsonString(String jsonString, int statusCode) {
    final json = jsonDecode(jsonString) as Map<String, dynamic>;
    return ApiErrorModel.fromJson(json, statusCode);
  }

  /// Create network error
  factory ApiErrorModel.networkError(String message) {
    return ApiErrorModel(
      message: message,
      statusCode: 0,
      errorCode: 'NETWORK_ERROR',
    );
  }

  /// Create timeout error
  factory ApiErrorModel.timeoutError() {
    return ApiErrorModel(
      message: 'Request timeout. Please try again.',
      statusCode: 408,
      errorCode: 'TIMEOUT',
    );
  }

  /// Create unknown error
  factory ApiErrorModel.unknown([String? message]) {
    return ApiErrorModel(
      message: message ?? 'An unexpected error occurred',
      statusCode: 500,
      errorCode: 'UNKNOWN_ERROR',
    );
  }

  // ============================================================================
  // TO JSON
  // ============================================================================

  /// Convert ApiErrorModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'status_code': statusCode,
      'error_code': errorCode,
      'details': details,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  /// Convert ApiErrorModel to JSON string
  String toJsonString() {
    return jsonEncode(toJson());
  }

  // ============================================================================
  // TO STRING
  // ============================================================================

  @override
  String toString() {
    return 'ApiErrorModel(statusCode: $statusCode, message: $message, errorCode: $errorCode)';
  }

  // ============================================================================
  // HELPER METHODS
  // ============================================================================

  /// Check if error is a network error
  bool get isNetworkError => statusCode == 0 || errorCode == 'NETWORK_ERROR';

  /// Check if error is a timeout
  bool get isTimeout => statusCode == 408 || errorCode == 'TIMEOUT';

  /// Check if error is unauthorized
  bool get isUnauthorized => statusCode == 401;

  /// Check if error is forbidden
  bool get isForbidden => statusCode == 403;

  /// Check if error is not found
  bool get isNotFound => statusCode == 404;

  /// Check if error is validation error
  bool get isValidationError => statusCode == 400 || statusCode == 422;

  /// Check if error is server error
  bool get isServerError => statusCode >= 500;

  /// Get user-friendly error message
  String get userFriendlyMessage {
    if (isNetworkError) {
      return 'Unable to connect. Please check your internet connection.';
    } else if (isTimeout) {
      return 'Request timed out. Please try again.';
    } else if (isUnauthorized) {
      return 'Please log in to continue.';
    } else if (isForbidden) {
      return 'You don\'t have permission to access this resource.';
    } else if (isNotFound) {
      return 'The requested resource was not found.';
    } else if (isServerError) {
      return 'Server error. Please try again later.';
    }
    return message;
  }
}
