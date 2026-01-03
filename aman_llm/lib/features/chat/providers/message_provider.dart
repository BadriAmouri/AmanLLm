// lib/features/chat/providers/message_provider.dart

import 'package:flutter/foundation.dart';
import '../../../core/models/message_model.dart';
import '../../../core/utils/logger.dart';
import '../services/message_service.dart';

/// Provider for message state management
class MessageProvider with ChangeNotifier {
  final MessageService _messageService = MessageService();

  // ============================================================================
  // MOCK MODE CONFIGURATION
  // ============================================================================
  
  /// Enable mock mode with predefined Arabic responses
  static const bool MOCK_MODE = true;
  
  /// Predefined mock responses in Arabic
  static const List<String> _mockResponses = [
    'بعد ستة أشهر من العمر نقدروا نبداو نعطيوا شوية خضرة مهروسة كيما البطاطا، الزرودية، الروز، الحبوب المدعمة بالحليب كيما الشوفان.',
    'قبل كلش، سقسيها الماء بزاف باش ما تتعرقش وتتدهور بسبب الجفاف. ومن بعد ديري لها إيكوغرافي على راسها باش تتأكدي بلي ماكانش زلال في المخ مع السخانة.',
    'لازم نعرفو إذا الرضعة طبيعية ولا اصطناعية، و إذا كاين مشكل في الوزن، و واش نوع الحليب اللي يغذي البيبي، لخاطر بعض الأنظمة الغذائية تاع الطفل تقدر تسبب التقيؤ عند البعض و التشنجات.',
  ];
  
  /// Counter for cycling through mock responses
  int _mockResponseIndex = 0;

  // ============================================================================
  // STATE VARIABLES
  // ============================================================================

  /// Messages grouped by chat ID
  Map<String, List<MessageModel>> _messagesByChat = {};

  /// Loading states
  bool _isLoading = false;
  bool _isSending = false;

  /// Error message
  String? _errorMessage;

  /// Current chat ID being viewed
  String? _currentChatId;

  // ============================================================================
  // GETTERS
  // ============================================================================

  /// Get all messages by chat ID
  Map<String, List<MessageModel>> get messagesByChat => _messagesByChat;

  /// Get messages for a specific chat
  List<MessageModel> getMessagesForChat(String chatId) {
    return _messagesByChat[chatId] ?? [];
  }

  /// Get messages for current chat
  List<MessageModel> get currentMessages {
    if (_currentChatId == null) return [];
    return _messagesByChat[_currentChatId] ?? [];
  }

  /// Loading state
  bool get isLoading => _isLoading;

  /// Sending state
  bool get isSending => _isSending;

  /// Error message
  String? get errorMessage => _errorMessage;

  /// Current chat ID
  String? get currentChatId => _currentChatId;

  /// Check if messages exist for a chat
  bool hasMessagesForChat(String chatId) {
    return _messagesByChat.containsKey(chatId) &&
        _messagesByChat[chatId]!.isNotEmpty;
  }

  /// Get message count for a specific chat
  int getMessageCountForChat(String chatId) {
    return _messagesByChat[chatId]?.length ?? 0;
  }

  // ============================================================================
  // SEND MESSAGE
  // ============================================================================

  /// Send a user message and receive AI response
  Future<void> sendMessage({
    required String chatId,
    required String content,
  }) async {
    _isSending = true;
    _errorMessage = null;
    notifyListeners();

    try {
      Logger.info('📤 Sending message to chat: $chatId');

      // Create optimistic user message
      final tempUserMessage = MessageModel(
        id: 'temp_${DateTime.now().millisecondsSinceEpoch}',
        chatId: chatId,
        content: content,
        isUser: true,
        timestamp: DateTime.now(),
        status: MessageStatus.sending,
      );

      // Add optimistic message to UI
      if (_messagesByChat[chatId] == null) {
        _messagesByChat[chatId] = [];
      }
      _messagesByChat[chatId]!.add(tempUserMessage);
      notifyListeners();

      // MOCK MODE: Simulate AI response with delay
      if (MOCK_MODE) {
        Logger.info('🎭 MOCK MODE: Simulating AI response...');
        
        // Wait 4 seconds to simulate AI processing
        await Future.delayed(const Duration(seconds: 4));
        
        // Remove temp message
        _messagesByChat[chatId]!
            .removeWhere((msg) => msg.id == tempUserMessage.id);
        
        // Create real user message
        final userMessage = MessageModel(
          id: 'user_${DateTime.now().millisecondsSinceEpoch}',
          chatId: chatId,
          content: content,
          isUser: true,
          timestamp: DateTime.now(),
          status: MessageStatus.sent,
        );
        
        // Get mock AI response (cycle through responses)
        final mockContent = _mockResponses[_mockResponseIndex % _mockResponses.length];
        _mockResponseIndex++;
        
        // Create mock AI response
        final aiResponse = MessageModel(
          id: 'ai_${DateTime.now().millisecondsSinceEpoch}',
          chatId: chatId,
          content: mockContent,
          isUser: false,
          timestamp: DateTime.now(),
          status: MessageStatus.sent,
        );
        
        // Add both messages to chat
        _messagesByChat[chatId]!.add(userMessage);
        _messagesByChat[chatId]!.add(aiResponse);
        
        Logger.success('✅ Mock message sent successfully');
        _isSending = false;
        notifyListeners();
        return;
      }

      // REAL MODE: Send message to backend
      final response = await _messageService.sendMessage(
        chatId: chatId,
        content: content,
      );

      // Remove temp message and add real messages
      _messagesByChat[chatId]!
          .removeWhere((msg) => msg.id == tempUserMessage.id);

      final userMessage = response['userMessage']!;
      final aiResponse = response['aiResponse']!;

      _messagesByChat[chatId]!.add(userMessage);
      _messagesByChat[chatId]!.add(aiResponse);

      Logger.success('✅ Message sent successfully');
      _isSending = false;
      notifyListeners();
    } catch (e) {
      Logger.error('❌ Failed to send message: $e');
      _errorMessage = e.toString();
      _isSending = false;

      // Mark temp message as failed
      if (_messagesByChat[chatId] != null) {
        final tempIndex = _messagesByChat[chatId]!.indexWhere(
          (msg) => msg.status == MessageStatus.sending,
        );
        if (tempIndex != -1) {
          _messagesByChat[chatId]![tempIndex] = _messagesByChat[chatId]![tempIndex]
              .copyWith(status: MessageStatus.failed);
        }
      }

      notifyListeners();
    }
  }

  // ============================================================================
  // LOAD MESSAGES
  // ============================================================================

  /// Load all messages for a specific chat
  Future<void> loadMessages(String chatId) async {
    _isLoading = true;
    _errorMessage = null;
    _currentChatId = chatId;
    notifyListeners();

    try {
      Logger.info('📥 Loading messages for chat: $chatId');

      final messages = await _messageService.getMessages(chatId);
      _messagesByChat[chatId] = messages;

      Logger.success('✅ Loaded ${messages.length} messages');
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      Logger.error('❌ Failed to load messages: $e');
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Refresh messages for current chat
  Future<void> refreshMessages() async {
    if (_currentChatId != null) {
      await loadMessages(_currentChatId!);
    }
  }

  // ============================================================================
  // GET LAST MESSAGE
  // ============================================================================

  /// Get the last message for a specific chat
  Future<MessageModel?> getLastMessage(String chatId) async {
    try {
      Logger.info('📥 Getting last message for chat: $chatId');

      final message = await _messageService.getLastMessage(chatId);

      if (message != null) {
        Logger.success('✅ Got last message');
      }

      return message;
    } catch (e) {
      Logger.error('❌ Failed to get last message: $e');
      return null;
    }
  }

  // ============================================================================
  // GET MESSAGE COUNT
  // ============================================================================

  /// Get message count from backend for a specific chat
  Future<int> getMessageCountFromBackend(String chatId) async {
    try {
      Logger.info('📊 Getting message count for chat: $chatId');

      final count = await _messageService.getMessageCount(chatId);

      Logger.success('✅ Message count: $count');
      return count;
    } catch (e) {
      Logger.error('❌ Failed to get message count: $e');
      return 0;
    }
  }

  // ============================================================================
  // DELETE MESSAGE
  // ============================================================================

  /// Delete a message
  Future<void> deleteMessage(String messageId, String chatId) async {
    try {
      Logger.info('🗑️ Deleting message: $messageId');

      await _messageService.deleteMessage(messageId);

      // Remove from local state
      if (_messagesByChat[chatId] != null) {
        _messagesByChat[chatId]!
            .removeWhere((msg) => msg.id == messageId);
      }

      Logger.success('✅ Message deleted');
      notifyListeners();
    } catch (e) {
      Logger.error('❌ Failed to delete message: $e');
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  // ============================================================================
  // RETRY FAILED MESSAGE
  // ============================================================================

  /// Retry sending a failed message
  Future<void> retryMessage(MessageModel message) async {
    await sendMessage(
      chatId: message.chatId,
      content: message.content,
    );

    // Remove the failed message
    if (_messagesByChat[message.chatId] != null) {
      _messagesByChat[message.chatId]!
          .removeWhere((msg) => msg.id == message.id);
      notifyListeners();
    }
  }

  // ============================================================================
  // CLEAR & RESET
  // ============================================================================

  /// Clear messages for a specific chat
  void clearMessagesForChat(String chatId) {
    _messagesByChat.remove(chatId);
    if (_currentChatId == chatId) {
      _currentChatId = null;
    }
    notifyListeners();
  }

  /// Clear all messages
  void clearAllMessages() {
    _messagesByChat.clear();
    _currentChatId = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Set current chat ID
  void setCurrentChatId(String chatId) {
    _currentChatId = chatId;
    notifyListeners();
  }

  // ============================================================================
  // STATISTICS
  // ============================================================================

  /// Get total message count across all chats
  int get totalMessageCount {
    return _messagesByChat.values
        .fold(0, (sum, messages) => sum + messages.length);
  }

  /// Get user message count for a chat
  int getUserMessageCount(String chatId) {
    if (_messagesByChat[chatId] == null) return 0;
    return _messagesByChat[chatId]!.where((msg) => msg.isUser).length;
  }

  /// Get AI message count for a chat
  int getAIMessageCount(String chatId) {
    if (_messagesByChat[chatId] == null) return 0;
    return _messagesByChat[chatId]!.where((msg) => msg.isAI).length;
  }

  /// Get latest message timestamp for a chat
  DateTime? getLatestTimestamp(String chatId) {
    if (_messagesByChat[chatId] == null || _messagesByChat[chatId]!.isEmpty) {
      return null;
    }
    return _messagesByChat[chatId]!.last.timestamp;
  }

  // ============================================================================
  // SEARCH & FILTER
  // ============================================================================

  /// Search messages in a specific chat
  List<MessageModel> searchMessagesInChat(String chatId, String query) {
    if (_messagesByChat[chatId] == null) return [];

    final lowerQuery = query.toLowerCase();
    return _messagesByChat[chatId]!
        .where((msg) => msg.content.toLowerCase().contains(lowerQuery))
        .toList();
  }

  /// Get user messages only for a chat
  List<MessageModel> getUserMessages(String chatId) {
    if (_messagesByChat[chatId] == null) return [];
    return _messagesByChat[chatId]!.where((msg) => msg.isUser).toList();
  }

  /// Get AI messages only for a chat
  List<MessageModel> getAIMessages(String chatId) {
    if (_messagesByChat[chatId] == null) return [];
    return _messagesByChat[chatId]!.where((msg) => msg.isAI).toList();
  }
}
