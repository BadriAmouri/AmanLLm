// lib/features/chat/providers/chat_provider.dart

import 'package:flutter/foundation.dart';
import '../../../core/models/models.dart';
import '../../../core/utils/logger.dart';
import '../services/chat_service.dart';

/// Provider for managing chat state
class ChatProvider extends ChangeNotifier {
  List<ChatModel> _chats = [];
  bool _isLoading = false;
  String? _errorMessage;
  ChatModel? _currentChat;

  // ============================================================================
  // GETTERS
  // ============================================================================

  List<ChatModel> get chats => _chats;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  ChatModel? get currentChat => _currentChat;
  bool get hasChats => _chats.isNotEmpty;
  int get chatCount => _chats.length;

  // ============================================================================
  // CREATE CHAT
  // ============================================================================

  /// Create a new chat
  Future<ChatModel?> createChat({String? title}) async {
    _setLoading(true);
    _clearError();

    try {
      Logger.info('Creating new chat${title != null ? ' with title: $title' : ''}...');
      
      final chat = await ChatService.createChat(title: title);
      
      // Add to the beginning of the list
      _chats.insert(0, chat);
      _currentChat = chat;
      
      Logger.success('Chat created successfully: ${chat.id}');
      
      _setLoading(false);
      notifyListeners();
      
      return chat;
    } on ChatException catch (e) {
      _setError(e.message);
      _setLoading(false);
      return null;
    } catch (e) {
      _setError('Failed to create chat: ${e.toString()}');
      _setLoading(false);
      return null;
    }
  }

  // ============================================================================
  // LOAD CHATS
  // ============================================================================

  /// Load all chats from server
  Future<void> loadChats() async {
    _setLoading(true);
    _clearError();

    try {
      Logger.info('Loading all chats...');
      
      final chats = await ChatService.getAllChats();
      
      _chats = chats;
      
      Logger.success('Loaded ${chats.length} chats');
      
      _setLoading(false);
      notifyListeners();
    } on ChatException catch (e) {
      _setError(e.message);
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load chats: ${e.toString()}');
      _setLoading(false);
    }
  }

  /// Refresh chats (pull-to-refresh)
  Future<void> refreshChats() async {
    _clearError();

    try {
      Logger.info('Refreshing chats...');
      
      final chats = await ChatService.getAllChats();
      
      _chats = chats;
      
      Logger.success('Refreshed ${chats.length} chats');
      
      notifyListeners();
    } on ChatException catch (e) {
      _setError(e.message);
    } catch (e) {
      _setError('Failed to refresh chats: ${e.toString()}');
    }
  }

  // ============================================================================
  // GET SINGLE CHAT
  // ============================================================================

  /// Get a single chat by ID
  Future<ChatModel?> getChatById(String chatId) async {
    _setLoading(true);
    _clearError();

    try {
      Logger.info('Loading chat: $chatId');
      
      final chat = await ChatService.getChatById(chatId);
      
      _currentChat = chat;
      
      // Update in the list if it exists
      final index = _chats.indexWhere((c) => c.id == chatId);
      if (index != -1) {
        _chats[index] = chat;
      }
      
      Logger.success('Chat loaded: ${chat.title}');
      
      _setLoading(false);
      notifyListeners();
      
      return chat;
    } on ChatException catch (e) {
      _setError(e.message);
      _setLoading(false);
      return null;
    } catch (e) {
      _setError('Failed to load chat: ${e.toString()}');
      _setLoading(false);
      return null;
    }
  }

  /// Set current chat (for navigation)
  void setCurrentChat(ChatModel? chat) {
    _currentChat = chat;
    notifyListeners();
  }

  // ============================================================================
  // DELETE CHAT
  // ============================================================================

  /// Delete a chat by ID
  Future<bool> deleteChat(String chatId) async {
    _clearError();

    try {
      Logger.info('Deleting chat: $chatId');
      
      final success = await ChatService.deleteChat(chatId);
      
      if (success) {
        // Remove from list
        _chats.removeWhere((c) => c.id == chatId);
        
        // Clear current chat if it was deleted
        if (_currentChat?.id == chatId) {
          _currentChat = null;
        }
        
        Logger.success('Chat deleted successfully');
        
        notifyListeners();
        return true;
      }
      
      return false;
    } on ChatException catch (e) {
      _setError(e.message);
      return false;
    } catch (e) {
      _setError('Failed to delete chat: ${e.toString()}');
      return false;
    }
  }

  // ============================================================================
  // LOCAL OPERATIONS
  // ============================================================================

  /// Update chat locally (e.g., after sending a message)
  void updateChatLocally(ChatModel updatedChat) {
    final index = _chats.indexWhere((c) => c.id == updatedChat.id);
    if (index != -1) {
      _chats[index] = updatedChat;
      
      // Move to top if it's not already there
      if (index != 0) {
        _chats.removeAt(index);
        _chats.insert(0, updatedChat);
      }
      
      notifyListeners();
    }
  }

  /// Add chat locally (optimistic update)
  void addChatLocally(ChatModel chat) {
    _chats.insert(0, chat);
    notifyListeners();
  }

  /// Remove chat locally (optimistic update)
  void removeChatLocally(String chatId) {
    _chats.removeWhere((c) => c.id == chatId);
    if (_currentChat?.id == chatId) {
      _currentChat = null;
    }
    notifyListeners();
  }

  // ============================================================================
  // SEARCH & FILTER
  // ============================================================================

  /// Search chats by title or last message
  List<ChatModel> searchChats(String query) {
    if (query.isEmpty) return _chats;
    
    final lowercaseQuery = query.toLowerCase();
    return _chats.where((chat) {
      return chat.title.toLowerCase().contains(lowercaseQuery) ||
          (chat.lastMessage?.toLowerCase().contains(lowercaseQuery) ?? false);
    }).toList();
  }

  /// Get pinned chats
  List<ChatModel> get pinnedChats {
    return _chats.where((chat) => chat.isPinned).toList();
  }

  /// Get unpinned chats
  List<ChatModel> get unpinnedChats {
    return _chats.where((chat) => !chat.isPinned).toList();
  }

  // ============================================================================
  // HELPER METHODS
  // ============================================================================

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    Logger.error('ChatProvider Error: $message');
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  /// Clear all chat data
  void clearChats() {
    _chats = [];
    _currentChat = null;
    _errorMessage = null;
    _isLoading = false;
    notifyListeners();
  }

  /// Get chat statistics
  Map<String, dynamic> getStatistics() {
    return {
      'total_chats': _chats.length,
      'pinned_chats': pinnedChats.length,
      'total_messages': _chats.fold<int>(0, (sum, chat) => sum + chat.messageCount),
      'chats_today': _chats.where((chat) => chat.ageInDays == 0).length,
      'chats_this_week': _chats.where((chat) => chat.ageInDays < 7).length,
    };
  }
}
