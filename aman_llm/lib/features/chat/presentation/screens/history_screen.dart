// lib/features/chat/presentation/screens/history_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/dimens.dart';
import '../../../../core/models/chat_model.dart';
import '../../../../core/utils/logger.dart';
import '../../providers/chat_provider.dart';
import 'chat_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _selected_filter = 'All';
  final List<String> _filters = ['All', 'Today', 'Yesterday', 'This Week', 'Older'];
  String _search_query = '';

  @override
  void initState() {
    super.initState();
    
    // Load chats when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadChats();
    });
  }

  Future<void> _loadChats() async {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    await chatProvider.loadChats();
  }

  Future<void> _refreshChats() async {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    await chatProvider.refreshChats();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatProvider>(
      builder: (context, chatProvider, child) {
        return Scaffold(
          backgroundColor: AppTheme.backgroundColor,
          appBar: _build_app_bar(),
          body: RefreshIndicator(
            onRefresh: _refreshChats,
            child: Column(
              children: [
                // Filter chips
                _build_filter_chips(),
                
                // Search bar
                _build_search_bar(),
                
                // Loading indicator
                if (chatProvider.isLoading && chatProvider.chats.isEmpty)
                  const Expanded(
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  )
                // Error message
                else if (chatProvider.errorMessage != null)
                  Expanded(
                    child: _build_error_state(chatProvider.errorMessage!),
                  )
                // Chat history list
                else
                  Expanded(
                    child: chatProvider.chats.isEmpty
                        ? _build_empty_state()
                        : _build_history_list(chatProvider),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget _build_app_bar() {
    return AppBar(
      backgroundColor: AppTheme.surfaceColor,
      elevation: 0,
      automaticallyImplyLeading: false,
      title: Text(
        'Chat History',
        style: AppTheme.heading3,
      ),
      actions: [
        IconButton(
          onPressed: () {
            _show_sort_options();
          },
          icon: const Icon(Icons.sort),
          color: AppTheme.iconPrimary,
        ),
        IconButton(
          onPressed: () {
            _show_options_menu();
          },
          icon: const Icon(Icons.more_vert),
          color: AppTheme.iconPrimary,
        ),
      ],
    );
  }

  Widget _build_filter_chips() {
    return Container(
      height: 50,
      color: AppTheme.surfaceColor,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.paddingM,
          vertical: AppDimens.paddingS,
        ),
        itemCount: _filters.length,
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final is_selected = _selected_filter == filter;
          
          return Padding(
            padding: const EdgeInsets.only(right: AppDimens.spacingS),
            child: FilterChip(
              label: Text(filter),
              selected: is_selected,
              onSelected: (selected) {
                setState(() {
                  _selected_filter = filter;
                });
              },
              backgroundColor: AppTheme.backgroundColor,
              selectedColor: AppTheme.primaryColor.withOpacity(0.2),
              labelStyle: AppTheme.bodyMedium.copyWith(
                color: is_selected
                    ? AppTheme.primaryColor
                    : AppTheme.textSecondary,
                fontWeight: is_selected ? FontWeight.w600 : FontWeight.w400,
              ),
              side: BorderSide(
                color: is_selected
                    ? AppTheme.primaryColor
                    : AppTheme.borderColor,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _build_search_bar() {
    return Container(
      padding: const EdgeInsets.all(AppDimens.paddingM),
      color: AppTheme.surfaceColor,
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Search chats...',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: AppTheme.backgroundColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusL),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppDimens.paddingM,
            vertical: AppDimens.paddingS,
          ),
        ),
        onChanged: (value) {
          setState(() {
            _search_query = value;
          });
        },
      ),
    );
  }

  Widget _build_history_list(ChatProvider chatProvider) {
    // Get chats and apply search filter
    List<ChatModel> chats = chatProvider.chats;
    
    if (_search_query.isNotEmpty) {
      chats = chatProvider.searchChats(_search_query);
    }
    
    // Apply time-based filter
    chats = _filterChatsByTime(chats);
    
    // Separate pinned and regular chats
    final pinned_chats = chats.where((chat) => chat.isPinned).toList();
    final regular_chats = chats.where((chat) => !chat.isPinned).toList();

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.paddingS),
      children: [
        // Pinned section
        if (pinned_chats.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.paddingL,
              vertical: AppDimens.paddingS,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.push_pin,
                  size: 16,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(width: AppDimens.spacingS),
                Text(
                  'PINNED',
                  style: AppTheme.labelSmall.copyWith(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          ...pinned_chats.map((chat) => _build_history_item(chat)),
          const SizedBox(height: AppDimens.spacingM),
        ],
        
        // Regular chats section
        if (regular_chats.isNotEmpty) ...[
          if (pinned_chats.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimens.paddingL,
                vertical: AppDimens.paddingS,
              ),
              child: Text(
                'ALL CHATS',
                style: AppTheme.labelSmall.copyWith(
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ...regular_chats.map((chat) => _build_history_item(chat)),
        ],
        
        // Empty state after filtering
        if (chats.isEmpty && _search_query.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(AppDimens.paddingXL),
            child: Center(
              child: Text(
                'No chats found matching "$_search_query"',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }
  
  List<ChatModel> _filterChatsByTime(List<ChatModel> chats) {
    if (_selected_filter == 'All') return chats;
    
    final now = DateTime.now();
    return chats.where((chat) {
      final age = chat.ageInDays;
      
      switch (_selected_filter) {
        case 'Today':
          return age == 0;
        case 'Yesterday':
          return age == 1;
        case 'This Week':
          return age < 7;
        case 'Older':
          return age >= 7;
        default:
          return true;
      }
    }).toList();
  }

  Widget _build_history_item(ChatModel chat) {
    return Dismissible(
      key: Key(chat.id),
      background: _build_delete_background(),
      secondaryBackground: _build_archive_background(),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          return await _confirm_delete(chat);
        } else {
          _archive_chat(chat);
          return false;
        }
      },
      onDismissed: (direction) async {
        final chatProvider = Provider.of<ChatProvider>(context, listen: false);
        final success = await chatProvider.deleteChat(chat.id);
        
        if (success) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Chat "${chat.title}" deleted'),
                action: SnackBarAction(
                  label: 'Undo',
                  onPressed: () {
                    // Re-add chat (would need to recreate via API)
                    chatProvider.addChatLocally(chat);
                  },
                ),
              ),
            );
          }
        } else {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Failed to delete chat'),
                backgroundColor: AppTheme.errorColor,
              ),
            );
          }
        }
      },
      child: InkWell(
        onTap: () {
          Logger.info('Opening chat: ${chat.id} - ${chat.title}');
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ChatScreen(chatId: chat.id),
            ),
          );
        },
        child: Container(
          margin: const EdgeInsets.symmetric(
            horizontal: AppDimens.paddingM,
            vertical: 4,
          ),
          padding: const EdgeInsets.all(AppDimens.paddingM),
          decoration: BoxDecoration(
            color: AppTheme.surfaceColor,
            borderRadius: BorderRadius.circular(AppDimens.radiusM),
            border: Border.all(color: AppTheme.borderColor.withOpacity(0.5)),
          ),
          child: Row(
            children: [
              // Chat icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryColor,
                      AppTheme.primaryColor.withOpacity(0.7),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(AppDimens.radiusM),
                ),
                child: const Icon(
                  Icons.chat_bubble_outline,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              
              const SizedBox(width: AppDimens.spacingM),
              
              // Chat info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            chat.title,
                            style: AppTheme.bodyLarge.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (chat.isPinned)
                          const Icon(
                            Icons.push_pin,
                            size: 16,
                            color: AppTheme.primaryColor,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      chat.lastMessage ?? 'No messages yet',
                      style: AppTheme.bodySmall.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: AppTheme.textTertiary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          chat.formattedTimestamp,
                          style: AppTheme.labelSmall.copyWith(
                            color: AppTheme.textTertiary,
                          ),
                        ),
                        const SizedBox(width: AppDimens.spacingM),
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 14,
                          color: AppTheme.textTertiary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${chat.messageCount} messages',
                          style: AppTheme.labelSmall.copyWith(
                            color: AppTheme.textTertiary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // More options
              IconButton(
                onPressed: () => _show_chat_options(chat),
                icon: const Icon(Icons.more_vert),
                color: AppTheme.iconSecondary,
                iconSize: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _build_delete_background() {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppDimens.paddingM,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: AppTheme.errorColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusM),
      ),
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.only(left: AppDimens.paddingL),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.delete, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            'Delete',
            style: AppTheme.bodyMedium.copyWith(
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _build_archive_background() {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppDimens.paddingM,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: Colors.blue,
        borderRadius: BorderRadius.circular(AppDimens.radiusM),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: AppDimens.paddingL),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            'Archive',
            style: AppTheme.bodyMedium.copyWith(
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.archive, color: Colors.white),
        ],
      ),
    );
  }

  Widget _build_empty_state() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.history,
            size: 64,
            color: AppTheme.iconSecondary.withOpacity(0.5),
          ),
          const SizedBox(height: AppDimens.spacingM),
          Text(
            'No Chat History',
            style: AppTheme.heading4.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: AppDimens.spacingS),
          Text(
            'Your conversations will appear here',
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _build_error_state(String errorMessage) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: AppTheme.errorColor.withOpacity(0.5),
          ),
          const SizedBox(height: AppDimens.spacingM),
          Text(
            'Error Loading Chats',
            style: AppTheme.heading4.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: AppDimens.spacingS),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingXL),
            child: Text(
              errorMessage,
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.textTertiary,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: AppDimens.spacingL),
          ElevatedButton.icon(
            onPressed: _loadChats,
            icon: const Icon(Icons.refresh),
            label: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Future<bool> _confirm_delete(ChatModel chat) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Chat'),
          content: Text('Are you sure you want to delete "${chat.title}"? This will permanently delete all messages in this conversation.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                'Delete',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.errorColor,
                ),
              ),
            ),
          ],
        );
      },
    ) ?? false;
  }

  void _archive_chat(ChatModel chat) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Chat "${chat.title}" archived'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {},
        ),
      ),
    );
  }

  void _show_chat_options(ChatModel chat) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimens.radiusL),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(
                  chat.isPinned ? Icons.push_pin_outlined : Icons.push_pin,
                ),
                title: Text(chat.isPinned ? 'Unpin' : 'Pin'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Implement pin/unpin via API when available
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Pin feature coming soon!')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.share_outlined),
                title: const Text('Share'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Share feature coming soon!')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.archive_outlined),
                title: const Text('Archive'),
                onTap: () {
                  Navigator.pop(context);
                  _archive_chat(chat);
                },
              ),
              ListTile(
                leading: Icon(Icons.delete_outline, color: AppTheme.errorColor),
                title: Text(
                  'Delete',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.errorColor,
                  ),
                ),
                onTap: () async {
                  Navigator.pop(context);
                  if (await _confirm_delete(chat)) {
                    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
                    await chatProvider.deleteChat(chat.id);
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _show_sort_options() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimens.radiusL),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Padding(
                padding: EdgeInsets.all(AppDimens.paddingM),
                child: Text(
                  'Sort By',
                  style: AppTheme.heading4,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.access_time),
                title: const Text('Most Recent'),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                leading: const Icon(Icons.chat_bubble_outline),
                title: const Text('Most Messages'),
                onTap: () => Navigator.pop(context),
              ),
              ListTile(
                leading: const Icon(Icons.sort_by_alpha),
                title: const Text('Alphabetical'),
                onTap: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  void _show_options_menu() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimens.radiusL),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.select_all),
                title: const Text('Select Chats'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Multi-select coming soon!')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.archive_outlined),
                title: const Text('View Archived'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Archived chats coming soon!')),
                  );
                },
              ),
              ListTile(
                leading: Icon(Icons.delete_sweep, color: AppTheme.errorColor),
                title: Text(
                  'Clear All',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.errorColor,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _show_clear_all_dialog();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _show_clear_all_dialog() {
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Clear All History'),
          content: const Text(
            'Are you sure you want to delete all chat history? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                
                // Delete all chats one by one
                final chats = List<ChatModel>.from(chatProvider.chats);
                int successCount = 0;
                
                for (final chat in chats) {
                  final success = await chatProvider.deleteChat(chat.id);
                  if (success) successCount++;
                }
                
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Deleted $successCount of ${chats.length} chats')),
                  );
                }
              },
              child: Text(
                'Clear All',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.errorColor,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}