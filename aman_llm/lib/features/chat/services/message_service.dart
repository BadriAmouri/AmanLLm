// lib/features/chat/services/message_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/models/message_model.dart';
import '../../../core/services/token_manager.dart';
import '../../../core/utils/logger.dart';

/// Service for message-related API calls
class MessageService {
  // ============================================================================
  // SEND MESSAGE (User message with AI auto-response)
  // ============================================================================

  /// Send a user message and receive AI response
  /// 
  /// POST /api/messages
  /// 
  /// Response includes both userMessage and aiResponse
  Future<Map<String, MessageModel>> sendMessage({
    required String chatId,
    required String content,
  }) async {
    final startTime = DateTime.now();
    final url = '${ApiConstants.baseUrl}${ApiConstants.sendMessageEndpoint}';
    
    // Ensure valid token (auto-refresh if needed)
    final isValid = await TokenManager.ensureValidToken();
    if (!isValid) {
      throw MessageException('Authentication required. Please login again.');
    }

    final token = TokenManager.getAccessToken()!;

    Logger.apiRequest(
      method: 'POST',
      endpoint: ApiConstants.sendMessageEndpoint,
      url: url,
      headers: ApiConstants.authHeaders(token),
      body: {
        'chat_id': chatId,
        'content': content,
      },
    );

    try {
      final response = await http
          .post(
            Uri.parse(url),
            headers: ApiConstants.authHeaders(token),
            body: jsonEncode({
              'chat_id': chatId,
              'content': content,
            }),
          )
          .timeout(ApiConstants.timeoutDuration);

      final duration = DateTime.now().difference(startTime);

      if (response.statusCode == 201) {
        final data = jsonDecode(response.body);

        Logger.apiSuccess(
          method: 'POST',
          endpoint: ApiConstants.sendMessageEndpoint,
          statusCode: response.statusCode,
          duration: duration,
          responseData: data,
        );

        // Parse userMessage and aiResponse
        final userMessage = MessageModel.fromJson(data['userMessage']);
        final aiResponse = MessageModel.fromJson(data['aiResponse']);

        return {
          'userMessage': userMessage,
          'aiResponse': aiResponse,
        };
      } else {
        final errorData = jsonDecode(response.body);
        Logger.apiError(
          method: 'POST',
          endpoint: ApiConstants.sendMessageEndpoint,
          statusCode: response.statusCode,
          duration: duration,
          errorMessage: errorData['message'] ?? 'Failed to send message',
          responseData: errorData,
        );

        throw MessageException(
          errorData['message'] ?? 'Failed to send message',
        );
      }
    } catch (e) {
      if (e is MessageException) rethrow;

      Logger.networkError(
        method: 'POST',
        endpoint: ApiConstants.sendMessageEndpoint,
        url: url,
        exception: e,
      );

      throw MessageException('Network error: ${e.toString()}');
    }
  }

  // ============================================================================
  // GET ALL MESSAGES FOR A CHAT
  // ============================================================================

  /// Get all messages for a specific chat
  /// 
  /// GET /api/messages/chat/{chatId}
  /// 
  /// Returns messages in chronological order
  Future<List<MessageModel>> getMessages(String chatId) async {
    final startTime = DateTime.now();
    final url = '${ApiConstants.baseUrl}${ApiConstants.getMessages}/$chatId';
    
    // Ensure valid token (auto-refresh if needed)
    final isValid = await TokenManager.ensureValidToken();
    if (!isValid) {
      throw MessageException('Authentication required. Please login again.');
    }

    final token = TokenManager.getAccessToken()!;

    Logger.apiRequest(
      method: 'GET',
      endpoint: '${ApiConstants.getMessages}/$chatId',
      url: url,
      headers: ApiConstants.authHeaders(token),
    );

    try {
      final response = await http
          .get(
            Uri.parse(url),
            headers: ApiConstants.authHeaders(token),
          )
          .timeout(ApiConstants.timeoutDuration);

      final duration = DateTime.now().difference(startTime);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        Logger.apiSuccess(
          method: 'GET',
          endpoint: '${ApiConstants.getMessages}/$chatId',
          statusCode: response.statusCode,
          duration: duration,
          responseData: data,
        );

        final messages = (data['messages'] as List)
            .map((json) => MessageModel.fromJson(json))
            .toList();

        return messages;
      } else {
        final errorData = jsonDecode(response.body);
        Logger.apiError(
          method: 'GET',
          endpoint: '${ApiConstants.getMessages}/$chatId',
          statusCode: response.statusCode,
          duration: duration,
          errorMessage: errorData['message'] ?? 'Failed to get messages',
          responseData: errorData,
        );

        throw MessageException(
          errorData['message'] ?? 'Failed to get messages',
        );
      }
    } catch (e) {
      if (e is MessageException) rethrow;

      Logger.networkError(
        method: 'GET',
        endpoint: '${ApiConstants.getMessages}/$chatId',
        url: url,
        exception: e,
      );

      throw MessageException('Network error: ${e.toString()}');
    }
  }

  // ============================================================================
  // GET LAST MESSAGE IN CHAT
  // ============================================================================

  /// Get the last message in a chat
  /// 
  /// GET /api/messages/chat/{chatId}/last
  Future<MessageModel?> getLastMessage(String chatId) async {
    final startTime = DateTime.now();
    final url = '${ApiConstants.baseUrl}${ApiConstants.getLastMessage}/$chatId/last';
    
    // Ensure valid token (auto-refresh if needed)
    final isValid = await TokenManager.ensureValidToken();
    if (!isValid) {
      throw MessageException('Authentication required. Please login again.');
    }

    final token = TokenManager.getAccessToken()!;

    Logger.apiRequest(
      method: 'GET',
      endpoint: '${ApiConstants.getLastMessage}/$chatId/last',
      url: url,
      headers: ApiConstants.authHeaders(token),
    );

    try {
      final response = await http
          .get(
            Uri.parse(url),
            headers: ApiConstants.authHeaders(token),
          )
          .timeout(ApiConstants.timeoutDuration);

      final duration = DateTime.now().difference(startTime);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        Logger.apiSuccess(
          method: 'GET',
          endpoint: '${ApiConstants.getLastMessage}/$chatId/last',
          statusCode: response.statusCode,
          duration: duration,
          responseData: data,
        );

        if (data['message'] != null) {
          return MessageModel.fromJson(data['message']);
        }
        return null;
      } else {
        final errorData = jsonDecode(response.body);
        Logger.apiError(
          method: 'GET',
          endpoint: '${ApiConstants.getLastMessage}/$chatId/last',
          statusCode: response.statusCode,
          duration: duration,
          errorMessage: errorData['message'] ?? 'Failed to get last message',
          responseData: errorData,
        );

        throw MessageException(
          errorData['message'] ?? 'Failed to get last message',
        );
      }
    } catch (e) {
      if (e is MessageException) rethrow;

      Logger.networkError(
        method: 'GET',
        endpoint: '${ApiConstants.getLastMessage}/$chatId/last',
        url: url,
        exception: e,
      );

      throw MessageException('Network error: ${e.toString()}');
    }
  }

  // ============================================================================
  // GET MESSAGE COUNT FOR CHAT
  // ============================================================================

  /// Get message count for a specific chat
  /// 
  /// GET /api/messages/chat/{chatId}/count
  Future<int> getMessageCount(String chatId) async {
    final startTime = DateTime.now();
    final url = '${ApiConstants.baseUrl}${ApiConstants.getMessageCount}/$chatId/count';
    
    // Ensure valid token (auto-refresh if needed)
    final isValid = await TokenManager.ensureValidToken();
    if (!isValid) {
      throw MessageException('Authentication required. Please login again.');
    }

    final token = TokenManager.getAccessToken()!;

    Logger.apiRequest(
      method: 'GET',
      endpoint: '${ApiConstants.getMessageCount}/$chatId/count',
      url: url,
      headers: ApiConstants.authHeaders(token),
    );

    try {
      final response = await http
          .get(
            Uri.parse(url),
            headers: ApiConstants.authHeaders(token),
          )
          .timeout(ApiConstants.timeoutDuration);

      final duration = DateTime.now().difference(startTime);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        Logger.apiSuccess(
          method: 'GET',
          endpoint: '${ApiConstants.getMessageCount}/$chatId/count',
          statusCode: response.statusCode,
          duration: duration,
          responseData: data,
        );

        return data['count'] as int;
      } else {
        final errorData = jsonDecode(response.body);
        Logger.apiError(
          method: 'GET',
          endpoint: '${ApiConstants.getMessageCount}/$chatId/count',
          statusCode: response.statusCode,
          duration: duration,
          errorMessage: errorData['message'] ?? 'Failed to get message count',
          responseData: errorData,
        );

        throw MessageException(
          errorData['message'] ?? 'Failed to get message count',
        );
      }
    } catch (e) {
      if (e is MessageException) rethrow;

      Logger.networkError(
        method: 'GET',
        endpoint: '${ApiConstants.getMessageCount}/$chatId/count',
        url: url,
        exception: e,
      );

      throw MessageException('Network error: ${e.toString()}');
    }
  }

  // ============================================================================
  // DELETE MESSAGE
  // ============================================================================

  /// Delete a specific message
  /// 
  /// DELETE /api/messages/{messageId}
  Future<void> deleteMessage(String messageId) async {
    final startTime = DateTime.now();
    final url = '${ApiConstants.baseUrl}${ApiConstants.deleteMessage}/$messageId';
    
    // Ensure valid token (auto-refresh if needed)
    final isValid = await TokenManager.ensureValidToken();
    if (!isValid) {
      throw MessageException('Authentication required. Please login again.');
    }

    final token = TokenManager.getAccessToken()!;

    Logger.apiRequest(
      method: 'DELETE',
      endpoint: '${ApiConstants.deleteMessage}/$messageId',
      url: url,
      headers: ApiConstants.authHeaders(token),
    );

    try {
      final response = await http
          .delete(
            Uri.parse(url),
            headers: ApiConstants.authHeaders(token),
          )
          .timeout(ApiConstants.timeoutDuration);

      final duration = DateTime.now().difference(startTime);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        Logger.apiSuccess(
          method: 'DELETE',
          endpoint: '${ApiConstants.deleteMessage}/$messageId',
          statusCode: response.statusCode,
          duration: duration,
          responseData: data,
        );
      } else {
        final errorData = jsonDecode(response.body);
        Logger.apiError(
          method: 'DELETE',
          endpoint: '${ApiConstants.deleteMessage}/$messageId',
          statusCode: response.statusCode,
          duration: duration,
          errorMessage: errorData['message'] ?? 'Failed to delete message',
          responseData: errorData,
        );

        throw MessageException(
          errorData['message'] ?? 'Failed to delete message',
        );
      }
    } catch (e) {
      if (e is MessageException) rethrow;

      Logger.networkError(
        method: 'DELETE',
        endpoint: '${ApiConstants.deleteMessage}/$messageId',
        url: url,
        exception: e,
      );

      throw MessageException('Network error: ${e.toString()}');
    }
  }
}

// ============================================================================
// EXCEPTION CLASS
// ============================================================================

/// Custom exception for message operations
class MessageException implements Exception {
  final String message;

  MessageException(this.message);

  @override
  String toString() => 'MessageException: $message';
}
