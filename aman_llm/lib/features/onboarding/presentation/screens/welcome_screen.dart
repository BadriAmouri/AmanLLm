// lib/features/onboarding/presentation/screens/welcome_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/dimens.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../core/utils/logger.dart';
import '../../../../widgets/bottom_nav_bar.dart';
import '../../../chat/providers/chat_provider.dart';
import '../widgets/onboarding_widgets.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool _isCreatingChat = false;

  Future<void> _handleGetStarted() async {
    setState(() {
      _isCreatingChat = true;
    });

    try {
      final chatProvider = Provider.of<ChatProvider>(context, listen: false);
      
      Logger.info('🚀 Creating initial chat from Welcome screen...');
      
      // Create a new chat with default title
      await chatProvider.createChat(title: 'New Conversation');
      
      Logger.success('✅ Initial chat created successfully');
      
      if (mounted) {
        // Navigate to home screen with bottom navigation (chat tab)
        Navigator.of(context).pushReplacementNamed(
          RouteConstants.chat,
        );
      }
    } catch (e) {
      Logger.error('❌ Failed to create initial chat: $e');
      
      if (mounted) {
        setState(() {
          _isCreatingChat = false;
        });
        
        // Show error message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to create chat: ${e.toString()}'),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: _handleGetStarted,
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.paddingL),
          child: Column(
            children: [
              // Back button
              Align(
                alignment: Alignment.topLeft,
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                  color: AppTheme.iconPrimary,
                ),
              ),

              const Spacer(flex: 2),

              // Logo
              const AmanLogo(size: AppDimens.logoSizeL),
              const SizedBox(height: AppDimens.spacingXL),

              // Welcome text
              Text(
                'Welcome to',
                style: AppTheme.heading2.copyWith(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Aman',
                style: AppTheme.heading1.copyWith(
                  color: AppTheme.primaryColor,
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppDimens.spacingM),

              // Description
              Text(
                'Start chatting with ChattyAI now.',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              Text(
                'You can ask me anything.',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),

              const Spacer(flex: 3),

              // Get Started button
              PrimaryActionButton(
                text: 'Get Started',
                on_pressed: _handleGetStarted,
                is_loading: _isCreatingChat,
              ),

              const SizedBox(height: AppDimens.spacingXL),

              // Bottom navigation preview
              const BottomNavPreview(),
            ],
          ),
        ),
      ),
    );
  }

}