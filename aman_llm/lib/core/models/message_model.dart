// lib/core/models/message_model.dart

import 'dart:convert';

/// Message model representing a chat message
class MessageModel {
  final String id;
  final String chatId;
  final String content;
  final bool isUser;
  final DateTime timestamp;
  final MessageStatus status;
  final Map<String, dynamic>? metadata;

  MessageModel({
    required this.id,
    required this.chatId,
    required this.content,
    required this.isUser,
    required this.timestamp,
    this.status = MessageStatus.sent,
    this.metadata,
  });

  // ============================================================================
  // FACTORY CONSTRUCTORS
  // ============================================================================

  /// Create MessageModel from JSON
  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as String,
      chatId: json['chat_id'] as String,
      content: json['content'] as String,
      isUser: json['is_user'] as bool? ?? json['role'] == 'user',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : DateTime.now(),
      status: MessageStatus.fromString(json['status'] as String?),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  /// Create MessageModel from JSON string
  factory MessageModel.fromJsonString(String jsonString) {
    final json = jsonDecode(jsonString) as Map<String, dynamic>;
    return MessageModel.fromJson(json);
  }

  // ============================================================================
  // TO JSON
  // ============================================================================

  /// Convert MessageModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'chat_id': chatId,
      'content': content,
      'is_user': isUser,
      'role': isUser ? 'user' : 'assistant',
      'timestamp': timestamp.toIso8601String(),
      'status': status.toString(),
      'metadata': metadata,
    };
  }

  /// Convert MessageModel to JSON string
  String toJsonString() {
    return jsonEncode(toJson());
  }

  // ============================================================================
  // COPY WITH
  // ============================================================================

  /// Create a copy of MessageModel with updated fields
  MessageModel copyWith({
    String? id,
    String? chatId,
    String? content,
    bool? isUser,
    DateTime? timestamp,
    MessageStatus? status,
    Map<String, dynamic>? metadata,
  }) {
    return MessageModel(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      content: content ?? this.content,
      isUser: isUser ?? this.isUser,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      metadata: metadata ?? this.metadata,
    );
  }

  // ============================================================================
  // EQUALITY & HASH CODE
  // ============================================================================

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is MessageModel &&
        other.id == id &&
        other.chatId == chatId &&
        other.content == content &&
        other.isUser == isUser;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        chatId.hashCode ^
        content.hashCode ^
        isUser.hashCode;
  }

  // ============================================================================
  // TO STRING
  // ============================================================================

  @override
  String toString() {
    return 'MessageModel(id: $id, chatId: $chatId, isUser: $isUser, status: $status, content: ${content.substring(0, content.length > 50 ? 50 : content.length)}...)';
  }

  // ============================================================================
  // HELPER METHODS
  // ============================================================================

  /// Get sender type as string
  String get senderType => isUser ? 'User' : 'AI';

  /// Get formatted timestamp
  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays == 0) {
      // Today - show time
      return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays == 1) {
      // Yesterday
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      // This week
      final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      return weekdays[timestamp.weekday - 1];
    } else {
      // Older
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }

  /// Check if message is from AI
  bool get isAI => !isUser;

  /// Check if message is being sent
  bool get isSending => status == MessageStatus.sending;

  /// Check if message failed to send
  bool get hasFailed => status == MessageStatus.failed;

  /// Check if message was sent successfully
  bool get wasSent => status == MessageStatus.sent;
}

// ============================================================================
// MESSAGE STATUS ENUM
// ============================================================================

/// Status of a message
enum MessageStatus {
  sending,
  sent,
  failed,
  read;

  @override
  String toString() {
    switch (this) {
      case MessageStatus.sending:
        return 'sending';
      case MessageStatus.sent:
        return 'sent';
      case MessageStatus.failed:
        return 'failed';
      case MessageStatus.read:
        return 'read';
    }
  }

  /// Create MessageStatus from string
  static MessageStatus fromString(String? status) {
    switch (status?.toLowerCase()) {
      case 'sending':
        return MessageStatus.sending;
      case 'sent':
        return MessageStatus.sent;
      case 'failed':
        return MessageStatus.failed;
      case 'read':
        return MessageStatus.read;
      default:
        return MessageStatus.sent;
    }
  }
}
