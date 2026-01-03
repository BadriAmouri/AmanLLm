// lib/features/chat/services/chat_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/models/models.dart';
import '../../../core/services/token_manager.dart';
import '../../../core/utils/logger.dart';

/// Service for handling chat-related API calls
class ChatService {
  ChatService._();

  // ============================================================================
  // CREATE CHAT
  // ============================================================================

  /// Create a new chat (with optional custom title)
  /// 
  /// Returns: ChatModel of the newly created chat
  /// Throws: ChatException on error
  static Future<ChatModel> createChat({String? title}) async {
    final startTime = DateTime.now();
    
    try {
      // Ensure valid token (auto-refresh if needed)
      final isValid = await TokenManager.ensureValidToken();
      if (!isValid) {
        throw ChatException(
          message: 'Authentication required. Please login again.',
          statusCode: 401,
        );
      }

      final token = TokenManager.getAccessToken()!;
      final url = '${ApiConstants.baseUrl}${ApiConstants.createChat}';
      
      // Prepare request body
      final body = title != null ? {'title': title} : <String, dynamic>{};

      // Log the outgoing request
      Logger.apiRequest(
        method: 'POST',
        endpoint: ApiConstants.createChat,
        url: url,
        headers: ApiConstants.authHeaders(token),
        body: body.isNotEmpty ? body : null,
      );

      // Make API call
      final response = await http
          .post(
            Uri.parse(url),
            headers: ApiConstants.authHeaders(token),
            body: jsonEncode(body),
          )
          .timeout(ApiConstants.timeoutDuration);

      final duration = DateTime.now().difference(startTime);

      // Log the response
      Logger.apiSuccess(
        method: 'POST',
        endpoint: ApiConstants.createChat,
        statusCode: response.statusCode,
        duration: duration,
        responseData: jsonDecode(response.body),
      );

      // Handle response
      if (response.statusCode == 201) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final chat = ChatModel.fromJson(data['chat'] as Map<String, dynamic>);
        return chat;
      } else {
        final errorData = jsonDecode(response.body) as Map<String, dynamic>;
        throw ChatException(
          message: errorData['message'] as String? ?? 'Failed to create chat',
          statusCode: response.statusCode,
        );
      }
    } on SocketException catch (e) {
      Logger.networkError(
        method: 'POST',
        endpoint: ApiConstants.createChat,
        url: '${ApiConstants.baseUrl}${ApiConstants.createChat}',
        exception: e,
      );
      
      throw ChatException(
        message: 'Failed to connect to server. Please check your internet connection.',
        statusCode: 0,
      );
    } on http.ClientException catch (e) {
      final duration = DateTime.now().difference(startTime);
      Logger.apiError(
        method: 'POST',
        endpoint: ApiConstants.createChat,
        statusCode: 0,
        duration: duration,
        exception: e,
      );
      
      throw ChatException(
        message: 'Network error occurred: ${e.message}',
        statusCode: 0,
      );
    } catch (e) {
      if (e is ChatException) rethrow;
      
      Logger.error('Create chat failed with unknown error', e);
      
      throw ChatException(
        message: 'An unexpected error occurred: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  // ============================================================================
  // GET ALL CHATS
  // ============================================================================

  /// Get all chats for the current user (with message counts)
  /// 
  /// Returns: List of ChatModel objects
  /// Throws: ChatException on error
  static Future<List<ChatModel>> getAllChats() async {
    final startTime = DateTime.now();
    
    try {
      // Ensure valid token (auto-refresh if needed)
      final isValid = await TokenManager.ensureValidToken();
      if (!isValid) {
        throw ChatException(
          message: 'Authentication required. Please login again.',
          statusCode: 401,
        );
      }

      final token = TokenManager.getAccessToken()!;
      final url = '${ApiConstants.baseUrl}${ApiConstants.getAllChats}';

      // Log the outgoing request
      Logger.apiRequest(
        method: 'GET',
        endpoint: ApiConstants.getAllChats,
        url: url,
        headers: ApiConstants.authHeaders(token),
      );

      // Make API call
      final response = await http
          .get(
            Uri.parse(url),
            headers: ApiConstants.authHeaders(token),
          )
          .timeout(ApiConstants.timeoutDuration);

      final duration = DateTime.now().difference(startTime);

      // Log the response
      Logger.apiSuccess(
        method: 'GET',
        endpoint: ApiConstants.getAllChats,
        statusCode: response.statusCode,
        duration: duration,
        responseData: jsonDecode(response.body),
      );

      // Handle response
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final chatsJson = data['chats'] as List;
        final chats = chatsJson
            .map((json) => ChatModel.fromJson(json as Map<String, dynamic>))
            .toList();
        
        Logger.success('Loaded ${chats.length} chats from server');
        return chats;
      } else {
        final errorData = jsonDecode(response.body) as Map<String, dynamic>;
        throw ChatException(
          message: errorData['message'] as String? ?? 'Failed to fetch chats',
          statusCode: response.statusCode,
        );
      }
    } on SocketException catch (e) {
      Logger.networkError(
        method: 'GET',
        endpoint: ApiConstants.getAllChats,
        url: '${ApiConstants.baseUrl}${ApiConstants.getAllChats}',
        exception: e,
      );
      
      throw ChatException(
        message: 'Failed to connect to server. Please check your internet connection.',
        statusCode: 0,
      );
    } on http.ClientException catch (e) {
      final duration = DateTime.now().difference(startTime);
      Logger.apiError(
        method: 'GET',
        endpoint: ApiConstants.getAllChats,
        statusCode: 0,
        duration: duration,
        exception: e,
      );
      
      throw ChatException(
        message: 'Network error occurred: ${e.message}',
        statusCode: 0,
      );
    } catch (e) {
      if (e is ChatException) rethrow;
      
      Logger.error('Get all chats failed with unknown error', e);
      
      throw ChatException(
        message: 'An unexpected error occurred: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  // ============================================================================
  // GET CHAT BY ID
  // ============================================================================

  /// Get a single chat by ID
  /// 
  /// Returns: ChatModel with full details
  /// Throws: ChatException on error
  static Future<ChatModel> getChatById(String chatId) async {
    final startTime = DateTime.now();
    
    try {
      // Ensure valid token (auto-refresh if needed)
      final isValid = await TokenManager.ensureValidToken();
      if (!isValid) {
        throw ChatException(
          message: 'Authentication required. Please login again.',
          statusCode: 401,
        );
      }

      final token = TokenManager.getAccessToken()!;
      final url = '${ApiConstants.baseUrl}${ApiConstants.getChatById}/$chatId';

      // Log the outgoing request
      Logger.apiRequest(
        method: 'GET',
        endpoint: '${ApiConstants.getChatById}/$chatId',
        url: url,
        headers: ApiConstants.authHeaders(token),
      );

      // Make API call
      final response = await http
          .get(
            Uri.parse(url),
            headers: ApiConstants.authHeaders(token),
          )
          .timeout(ApiConstants.timeoutDuration);

      final duration = DateTime.now().difference(startTime);

      // Log the response
      Logger.apiSuccess(
        method: 'GET',
        endpoint: '${ApiConstants.getChatById}/$chatId',
        statusCode: response.statusCode,
        duration: duration,
        responseData: jsonDecode(response.body),
      );

      // Handle response
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final chat = ChatModel.fromJson(data['chat'] as Map<String, dynamic>);
        return chat;
      } else {
        final errorData = jsonDecode(response.body) as Map<String, dynamic>;
        throw ChatException(
          message: errorData['message'] as String? ?? 'Failed to fetch chat',
          statusCode: response.statusCode,
        );
      }
    } on SocketException catch (e) {
      Logger.networkError(
        method: 'GET',
        endpoint: '${ApiConstants.getChatById}/$chatId',
        url: '${ApiConstants.baseUrl}${ApiConstants.getChatById}/$chatId',
        exception: e,
      );
      
      throw ChatException(
        message: 'Failed to connect to server. Please check your internet connection.',
        statusCode: 0,
      );
    } on http.ClientException catch (e) {
      final duration = DateTime.now().difference(startTime);
      Logger.apiError(
        method: 'GET',
        endpoint: '${ApiConstants.getChatById}/$chatId',
        statusCode: 0,
        duration: duration,
        exception: e,
      );
      
      throw ChatException(
        message: 'Network error occurred: ${e.message}',
        statusCode: 0,
      );
    } catch (e) {
      if (e is ChatException) rethrow;
      
      Logger.error('Get chat by ID failed with unknown error', e);
      
      throw ChatException(
        message: 'An unexpected error occurred: ${e.toString()}',
        statusCode: 0,
      );
    }
  }

  // ============================================================================
  // DELETE CHAT
  // ============================================================================

  /// Delete a chat by ID
  /// WARNING: This permanently deletes the chat and all its messages!
  /// 
  /// Returns: true if successful
  /// Throws: ChatException on error
  static Future<bool> deleteChat(String chatId) async {
    final startTime = DateTime.now();
    
    try {
      // Ensure valid token (auto-refresh if needed)
      final isValid = await TokenManager.ensureValidToken();
      if (!isValid) {
        throw ChatException(
          message: 'Authentication required. Please login again.',
          statusCode: 401,
        );
      }

      final token = TokenManager.getAccessToken()!;
      final url = '${ApiConstants.baseUrl}${ApiConstants.deleteChat}/$chatId';

      // Log the outgoing request
      Logger.apiRequest(
        method: 'DELETE',
        endpoint: '${ApiConstants.deleteChat}/$chatId',
        url: url,
        headers: ApiConstants.authHeaders(token),
      );

      // Make API call
      final response = await http
          .delete(
            Uri.parse(url),
            headers: ApiConstants.authHeaders(token),
          )
          .timeout(ApiConstants.timeoutDuration);

      final duration = DateTime.now().difference(startTime);

      // Log the response
      Logger.apiSuccess(
        method: 'DELETE',
        endpoint: '${ApiConstants.deleteChat}/$chatId',
        statusCode: response.statusCode,
        duration: duration,
        responseData: jsonDecode(response.body),
      );

      // Handle response
      if (response.statusCode == 200) {
        Logger.success('Chat deleted successfully: $chatId');
        return true;
      } else {
        final errorData = jsonDecode(response.body) as Map<String, dynamic>;
        throw ChatException(
          message: errorData['message'] as String? ?? 'Failed to delete chat',
          statusCode: response.statusCode,
        );
      }
    } on SocketException catch (e) {
      Logger.networkError(
        method: 'DELETE',
        endpoint: '${ApiConstants.deleteChat}/$chatId',
        url: '${ApiConstants.baseUrl}${ApiConstants.deleteChat}/$chatId',
        exception: e,
      );
      
      throw ChatException(
        message: 'Failed to connect to server. Please check your internet connection.',
        statusCode: 0,
      );
    } on http.ClientException catch (e) {
      final duration = DateTime.now().difference(startTime);
      Logger.apiError(
        method: 'DELETE',
        endpoint: '${ApiConstants.deleteChat}/$chatId',
        statusCode: 0,
        duration: duration,
        exception: e,
      );
      
      throw ChatException(
        message: 'Network error occurred: ${e.message}',
        statusCode: 0,
      );
    } catch (e) {
      if (e is ChatException) rethrow;
      
      Logger.error('Delete chat failed with unknown error', e);
      
      throw ChatException(
        message: 'An unexpected error occurred: ${e.toString()}',
        statusCode: 0,
      );
    }
  }
}

// ============================================================================
// CUSTOM EXCEPTION
// ============================================================================

/// Custom exception for chat errors
class ChatException implements Exception {
  final String message;
  final int statusCode;

  ChatException({
    required this.message,
    required this.statusCode,
  });

  @override
  String toString() => message;
}
