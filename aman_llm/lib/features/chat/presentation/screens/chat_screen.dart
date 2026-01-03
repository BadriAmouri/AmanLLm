// lib/features/chat/presentation/screens/chat_screen.dart

import 'package:aman_llm/widgets/bottom_nav_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/dimens.dart';
import '../../../../core/models/message_model.dart';
import '../../../../core/utils/logger.dart';
import '../../../chat/providers/message_provider.dart';
import '../../../chat/providers/chat_provider.dart';

class ChatScreen extends StatefulWidget {
  final String? initial_message;
  final String? chatId; // Add chatId parameter

  const ChatScreen({
    super.key,
    this.initial_message,
    this.chatId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _message_controller = TextEditingController();
  final ScrollController _scroll_controller = ScrollController();
  String _selected_category = 'All';
  String? _currentChatId;

  final List<CategoryChip> _categories = [
    CategoryChip(label: 'All', icon: Icons.apps),
    CategoryChip(label: 'Pregnancy', icon: Icons.pregnant_woman),
    CategoryChip(label: 'Newborn Care', icon: Icons.child_care),
    CategoryChip(label: 'Nutrition', icon: Icons.restaurant),
    CategoryChip(label: 'Vaccinations', icon: Icons.vaccines),
    CategoryChip(label: 'Emergency Signals', icon: Icons.warning_amber_rounded),
  ];

  final List<String> _ai_capabilities = [
    'Remembers what user said\nearlier in the conversation',
    'Allows user to provide\nfollow-up corrections With Ai',
    'Limited knowledge of world\nand events after 2021',
    'May occasionally generate\nincorrect information',
    'May occasionally produce harmful\ninstructions or biased content',
  ];

  @override
  void initState() {
    super.initState();
    
    // Set initial message if provided
    if (widget.initial_message != null && widget.initial_message!.isNotEmpty) {
      _message_controller.text = widget.initial_message!;
    }
    
    // Initialize chat
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeChat();
    });
  }

  Future<void> _initializeChat() async {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    final messageProvider = Provider.of<MessageProvider>(context, listen: false);
    
    // Use provided chatId or get the most recent chat
    if (widget.chatId != null) {
      _currentChatId = widget.chatId;
    } else {
      // Get the most recent chat or create a new one
      if (chatProvider.chats.isEmpty) {
        await chatProvider.loadChats();
      }
      
      if (chatProvider.chats.isNotEmpty) {
        _currentChatId = chatProvider.chats.first.id;
      } else {
        // Create a new chat if none exists
        Logger.info('No chats found, creating new chat...');
        await chatProvider.createChat(title: 'New Conversation');
        if (chatProvider.chats.isNotEmpty) {
          _currentChatId = chatProvider.chats.first.id;
        }
      }
    }
    
    // Load messages for this chat
    if (_currentChatId != null) {
      Logger.info('Loading messages for chat: $_currentChatId');
      await messageProvider.loadMessages(_currentChatId!);
      _scroll_to_bottom();
    }
  }

  @override
  void dispose() {
    _message_controller.dispose();
    _scroll_controller.dispose();
    super.dispose();
  }

  Future<void> _send_message() async {
    final text = _message_controller.text.trim();
    if (text.isEmpty) return;

    // Check if we have a chat ID
    if (_currentChatId == null) {
      Logger.error('No chat ID available');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please create a chat first'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final messageProvider = Provider.of<MessageProvider>(context, listen: false);

    // Clear input immediately for better UX
    _message_controller.clear();
    
    // Scroll to bottom to show the optimistic message
    _scroll_to_bottom();

    try {
      Logger.info('📤 Sending message: $text');
      
      // Send message via API (includes both user message and AI response)
      await messageProvider.sendMessage(
        chatId: _currentChatId!,
        content: text,
      );
      
      Logger.success('✅ Message sent and AI response received');
      
      // Scroll to bottom to show new messages
      _scroll_to_bottom();
      
    } catch (e) {
      Logger.error('❌ Failed to send message: $e');
      
      // Show error to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send message: ${e.toString()}'),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: () {
                _message_controller.text = text;
              },
            ),
          ),
        );
      }
    }
  }

  void _scroll_to_bottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scroll_controller.hasClients) {
        _scroll_controller.animateTo(
          _scroll_controller.position.maxScrollExtent,
          duration: AppDimens.animationNormal,
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<MessageProvider>(
      builder: (context, messageProvider, child) {
        final messages = _currentChatId != null
            ? messageProvider.getMessagesForChat(_currentChatId!)
            : <MessageModel>[];
        
        return Scaffold(
          backgroundColor: AppTheme.backgroundColor,
          body: SafeArea(
            child: Column(
              children: [
                // Header with back button and menu
                _build_header(),

                // Category chips
                if (messages.isEmpty) _build_category_chips(),

                // Aman branding
                if (messages.isEmpty) _build_branding(),

                // Messages or capability cards
                Expanded(
                  child: messages.isEmpty
                      ? _build_capability_cards()
                      : _build_messages_list(messages),
                ),

                // Loading indicator when sending
                if (messageProvider.isSending) _build_loading_indicator(),

                // Input area
                _build_input_area(messageProvider.isSending),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _build_header() {
    return Padding(
      padding: const EdgeInsets.all(AppDimens.paddingM),
      child: Row(
        children: [
          Text(
            'Aman',
            style: AppTheme.heading3.copyWith(
              color: AppTheme.primaryColor,
            ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () {
              // Show menu options
            },
            icon: const Icon(Icons.more_horiz),
            color: AppTheme.iconSecondary,
          ),
        ],
      ),
    );
  }

  Widget _build_category_chips() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingM),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        itemBuilder: (context, index) {
          final category = _categories[index];
          final is_selected = _selected_category == category.label;

          return Padding(
            padding: const EdgeInsets.only(right: AppDimens.spacingS),
            child: FilterChip(
              selected: is_selected,
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (category.icon != null) ...[
                    Icon(
                      category.icon,
                      size: 18,
                      color: is_selected ? AppTheme.primaryColor : AppTheme.iconSecondary,
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(category.label),
                ],
              ),
              onSelected: (selected) {
                setState(() {
                  _selected_category = category.label;
                });
              },
              backgroundColor: is_selected
                  ? AppTheme.primaryColor.withOpacity(0.1)
                  : AppTheme.cardBackground,
              selectedColor: AppTheme.primaryColor.withOpacity(0.15),
              checkmarkColor: AppTheme.primaryColor,
              labelStyle: AppTheme.bodySmall.copyWith(
                color: is_selected ? AppTheme.primaryColor : AppTheme.textSecondary,
                fontWeight: is_selected ? FontWeight.w600 : FontWeight.w400,
              ),
              side: BorderSide(
                color: is_selected ? AppTheme.primaryColor : Colors.transparent,
                width: 1,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimens.radiusL),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _build_branding() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.spacingL),
      child: Text(
        'Aman',
        style: AppTheme.heading1.copyWith(
          color: AppTheme.primaryColor,
          fontSize: 36,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _build_capability_cards() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.paddingL,
        vertical: AppDimens.paddingM,
      ),
      itemCount: _ai_capabilities.length,
      itemBuilder: (context, index) {
        return Container(
          margin: const EdgeInsets.only(bottom: AppDimens.spacingM),
          padding: const EdgeInsets.all(AppDimens.paddingL),
          decoration: BoxDecoration(
            color: AppTheme.cardBackground,
            borderRadius: BorderRadius.circular(AppDimens.radiusM),
          ),
          child: Text(
            _ai_capabilities[index],
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.textSecondary,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
        );
      },
    );
  }

  Widget _build_messages_list(List<MessageModel> messages) {
    return ListView.builder(
      controller: _scroll_controller,
      padding: const EdgeInsets.all(AppDimens.paddingM),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        return _build_message_item(message, index, messages.length);
      },
    );
  }

  Widget _build_message_item(MessageModel message, int index, int totalMessages) {
    if (message.isUser) {
      return _build_user_message(message);
    } else {
      return _build_ai_message(message, index, totalMessages);
    }
  }

  Widget _build_user_message(MessageModel message) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.spacingL),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(AppDimens.paddingM),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor,
                borderRadius: BorderRadius.circular(AppDimens.radiusL),
              ),
              child: Text(
                message.content,
                style: AppTheme.bodySmall.copyWith(
                  color: Colors.white,
                  fontSize: 14.0,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppDimens.spacingM),
          CircleAvatar(
            radius: 20,
            backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
            child: const Icon(
              Icons.person,
              color: AppTheme.primaryColor,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _build_ai_message(MessageModel message, int index, int totalMessages) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // AI avatar
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(AppDimens.radiusS),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppDimens.spacingM),
              // Message content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message.content,
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textPrimary,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: AppDimens.spacingM),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.copy_outlined, size: 20),
                          color: AppTheme.iconSecondary,
                          onPressed: () {
                            // Copy message
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.share_outlined, size: 20),
                          color: AppTheme.iconSecondary,
                          onPressed: () {
                            // Share message
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _build_loading_indicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.spacingL),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AI avatar
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              borderRadius: BorderRadius.circular(AppDimens.radiusS),
            ),
            child: const Icon(
              Icons.auto_awesome,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: AppDimens.spacingM),
          // Typing indicator
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI is typing...',
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textSecondary,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: AppDimens.spacingS),
                Row(
                  children: [
                    _build_typing_dot(delay: 0),
                    const SizedBox(width: 4),
                    _build_typing_dot(delay: 200),
                    const SizedBox(width: 4),
                    _build_typing_dot(delay: 400),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _build_typing_dot({required int delay}) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 600),
      builder: (context, value, child) {
        return Opacity(
          opacity: 0.3 + (value * 0.7),
          child: Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              shape: BoxShape.circle,
            ),
          ),
        );
      },
      onEnd: () {},
    );
  }

  Widget _build_input_area(bool isSending) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.paddingM),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.backgroundColor,
                  borderRadius: BorderRadius.circular(AppDimens.radiusL),
                  border: Border.all(color: AppTheme.borderColor),
                ),
                child: TextField(
                  controller: _message_controller,
                  enabled: !isSending,
                  decoration: InputDecoration(
                    hintText: isSending ? 'Sending...' : 'Send a message...',
                    hintStyle: AppTheme.bodySmall.copyWith(
                      color: AppTheme.textPrimary,
                    ),
                    
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppDimens.paddingM,
                      vertical: AppDimens.paddingM,
                    ),
                  ),
                  style: AppTheme.bodySmall.copyWith(
                    color: AppTheme.textPrimary,
                    fontWeight:  FontWeight.w700,
                  ),
                  maxLines: null,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (value) => isSending ? null : _send_message(),
                ),
              ),
            ),
            const SizedBox(width: AppDimens.spacingS),
            Container(
              decoration: BoxDecoration(
                color: isSending 
                    ? AppTheme.primaryColor.withOpacity(0.5)
                    : AppTheme.primaryColor,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: isSending ? null : _send_message,
                icon: isSending 
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.send),
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Category chip model for UI categorization
class CategoryChip {
  final String label;
  final IconData? icon;

  CategoryChip({
    required this.label,
    this.icon,
  });
}