// lib/core/models/auth_response_model.dart

import 'dart:convert';
import 'user_model.dart';

/// Response model for authentication endpoints (register/login)
class AuthResponseModel {
  final String message;
  final String token;
  final UserModel user;

  AuthResponseModel({
    required this.message,
    required this.token,
    required this.user,
  });

  // ============================================================================
  // FACTORY CONSTRUCTORS
  // ============================================================================

  /// Create AuthResponseModel from JSON
  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      message: json['message'] as String? ?? 'Success',
      token: json['token'] as String,
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
    );
  }

  /// Create AuthResponseModel from JSON string
  factory AuthResponseModel.fromJsonString(String jsonString) {
    final json = jsonDecode(jsonString) as Map<String, dynamic>;
    return AuthResponseModel.fromJson(json);
  }

  // ============================================================================
  // TO JSON
  // ============================================================================

  /// Convert AuthResponseModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'message': message,
      'token': token,
      'user': user.toJson(),
    };
  }

  /// Convert AuthResponseModel to JSON string
  String toJsonString() {
    return jsonEncode(toJson());
  }

  // ============================================================================
  // COPY WITH
  // ============================================================================

  /// Create a copy of AuthResponseModel with updated fields
  AuthResponseModel copyWith({
    String? message,
    String? token,
    UserModel? user,
  }) {
    return AuthResponseModel(
      message: message ?? this.message,
      token: token ?? this.token,
      user: user ?? this.user,
    );
  }

  // ============================================================================
  // TO STRING
  // ============================================================================

  @override
  String toString() {
    return 'AuthResponseModel(message: $message, token: ${token.substring(0, 20)}..., user: ${user.fullName})';
  }
}
