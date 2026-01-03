// lib/core/models/chat_model.dart

import 'dart:convert';
import 'message_model.dart';

/// Chat model representing a conversation
class ChatModel {
  final String id;
  final String userId;
  final String title;
  final String? lastMessage;
  final DateTime lastMessageTime;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isPinned;
  final int messageCount;
  final List<MessageModel>? messages;
  final Map<String, dynamic>? metadata;

  ChatModel({
    required this.id,
    required this.userId,
    required this.title,
    this.lastMessage,
    required this.lastMessageTime,
    required this.createdAt,
    this.updatedAt,
    this.isPinned = false,
    this.messageCount = 0,
    this.messages,
    this.metadata,
  });

  // ============================================================================
  // FACTORY CONSTRUCTORS
  // ============================================================================

  /// Create ChatModel from JSON
  factory ChatModel.fromJson(Map<String, dynamic> json) {
    // Handle message count from different API response structures
    int messageCount = 0;
    if (json['message_count'] != null) {
      messageCount = json['message_count'] as int;
    } else if (json['messages'] != null && json['messages'] is List) {
      final messagesList = json['messages'] as List;
      if (messagesList.isNotEmpty && messagesList[0] is Map) {
        final firstItem = messagesList[0] as Map<String, dynamic>;
        if (firstItem.containsKey('count')) {
          messageCount = firstItem['count'] as int;
        }
      }
    }
    
    return ChatModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      title: json['title'] as String? ?? 'New Conversation',
      lastMessage: json['last_message'] as String?,
      lastMessageTime: json['last_message_time'] != null
          ? DateTime.parse(json['last_message_time'] as String)
          : (json['updated_at'] != null 
              ? DateTime.parse(json['updated_at'] as String)
              : DateTime.now()),
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      isPinned: json['is_pinned'] as bool? ?? false,
      messageCount: messageCount,
      messages: null, // Don't parse messages array with count object
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  /// Create ChatModel from JSON string
  factory ChatModel.fromJsonString(String jsonString) {
    final json = jsonDecode(jsonString) as Map<String, dynamic>;
    return ChatModel.fromJson(json);
  }

  /// Create new empty chat
  factory ChatModel.newChat({
    required String userId,
    String? title,
  }) {
    final now = DateTime.now();
    return ChatModel(
      id: 'temp_${now.millisecondsSinceEpoch}',
      userId: userId,
      title: title ?? 'New Chat',
      lastMessage: null,
      lastMessageTime: now,
      createdAt: now,
      isPinned: false,
      messageCount: 0,
      messages: [],
    );
  }

  // ============================================================================
  // TO JSON
  // ============================================================================

  /// Convert ChatModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'last_message': lastMessage,
      'last_message_time': lastMessageTime.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'is_pinned': isPinned,
      'message_count': messageCount,
      'messages': messages?.map((m) => m.toJson()).toList(),
      'metadata': metadata,
    };
  }

  /// Convert ChatModel to JSON string
  String toJsonString() {
    return jsonEncode(toJson());
  }

  // ============================================================================
  // COPY WITH
  // ============================================================================

  /// Create a copy of ChatModel with updated fields
  ChatModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? lastMessage,
    DateTime? lastMessageTime,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isPinned,
    int? messageCount,
    List<MessageModel>? messages,
    Map<String, dynamic>? metadata,
  }) {
    return ChatModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageTime: lastMessageTime ?? this.lastMessageTime,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isPinned: isPinned ?? this.isPinned,
      messageCount: messageCount ?? this.messageCount,
      messages: messages ?? this.messages,
      metadata: metadata ?? this.metadata,
    );
  }

  // ============================================================================
  // EQUALITY & HASH CODE
  // ============================================================================

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ChatModel &&
        other.id == id &&
        other.userId == userId &&
        other.title == title &&
        other.isPinned == isPinned;
  }

  @override
  int get hashCode {
    return id.hashCode ^ userId.hashCode ^ title.hashCode ^ isPinned.hashCode;
  }

  // ============================================================================
  // TO STRING
  // ============================================================================

  @override
  String toString() {
    return 'ChatModel(id: $id, title: $title, messageCount: $messageCount, isPinned: $isPinned)';
  }

  // ============================================================================
  // HELPER METHODS
  // ============================================================================

  /// Get formatted last message time
  String get formattedLastMessageTime {
    final now = DateTime.now();
    final difference = now.difference(lastMessageTime);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inDays == 0) {
      // Today - show time
      return '${lastMessageTime.hour.toString().padLeft(2, '0')}:${lastMessageTime.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return weekdays[lastMessageTime.weekday - 1];
    } else if (difference.inDays < 30) {
      return '${difference.inDays}d ago';
    } else {
      return '${lastMessageTime.day}/${lastMessageTime.month}/${lastMessageTime.year}';
    }
  }
  
  /// Get formatted timestamp (alias for formattedLastMessageTime)
  String get formattedTimestamp => formattedLastMessageTime;

  /// Get preview of last message (truncated)
  String get lastMessagePreview {
    if (lastMessage == null || lastMessage!.isEmpty) {
      return 'No messages yet';
    }
    const maxLength = 50;
    if (lastMessage!.length <= maxLength) {
      return lastMessage!;
    }
    return '${lastMessage!.substring(0, maxLength)}...';
  }

  /// Check if chat has messages
  bool get hasMessages => messageCount > 0 || (messages?.isNotEmpty ?? false);

  /// Check if chat is empty
  bool get isEmpty => !hasMessages;

  /// Check if chat is a new/temporary chat
  bool get isTemporary => id.startsWith('temp_');

  /// Get chat age in days
  int get ageInDays => DateTime.now().difference(createdAt).inDays;
}
