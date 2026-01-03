// lib/app/router.dart

import 'package:flutter/material.dart';
import '../core/constants/route_constants.dart';
import '../core/theme/app_theme.dart';
import '../features/onboarding/presentation/screens/splash_screen.dart';
import '../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../features/onboarding/presentation/screens/profile_setup_screen.dart';
import '../features/onboarding/presentation/screens/welcome_screen.dart';
import '../features/home/presentation/screens/home_screen.dart';
import '../features/home/presentation/screens/main_navigation_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/chat/presentation/screens/chat_screen.dart';
import '../features/chat/presentation/screens/history_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';

/// App router class for managing navigation
class AppRouter {
  AppRouter._();

  /// Generate route based on route settings
  static Route<dynamic> generate_route(RouteSettings settings) {
    // Extract arguments if any
    final args = settings.arguments;

    switch (settings.name) {
      // ========================================================================
      // ONBOARDING ROUTES
      // ========================================================================
      
      case RouteConstants.splash:
        return _build_route(
          const SplashScreen(),
          settings: settings,
        );

      case RouteConstants.onboarding:
        return _build_route(
          const OnboardingScreen(),
          settings: settings,
        );

      case RouteConstants.profileSetup:
        return _build_route(
          const ProfileSetupScreen(),
          settings: settings,
        );

      case RouteConstants.welcome:
        return _build_route(
          const WelcomeScreen(),
          settings: settings,
        );

      // ========================================================================
      // MAIN APP ROUTES
      // ========================================================================
      
      case RouteConstants.home:
        return _build_route(
          const HomeScreen(),
          settings: settings,
        );

      case RouteConstants.chat:
        return _build_route(
          const MainNavigationScreen(initialIndex: 0), // Start on Chat tab
          settings: settings,
        );

      case RouteConstants.history:
        return _build_route(
          const MainNavigationScreen(initialIndex: 1), // Start on History tab
          settings: settings,
        );

      // ========================================================================
      // PROFILE ROUTES
      // ========================================================================
      
      case RouteConstants.profile:
        return _build_route(
          const MainNavigationScreen(initialIndex: 2), // Start on Profile tab
          settings: settings,
        );

      case RouteConstants.settings:
        return _build_route(
          const SettingsScreen(),
          settings: settings,
        );

      case RouteConstants.editProfile:
        return _build_route(
          const _ComingSoonScreen(title: 'Edit Profile'),
          settings: settings,
        );

      // ========================================================================
      // DEFAULT CASE
      // ========================================================================
      
      default:
        return _build_route(
          const _NotFoundScreen(),
          settings: settings,
        );
    }
  }

  /// Build material page route with custom transitions
  static MaterialPageRoute _build_route(
    Widget page, {
    required RouteSettings settings,
    bool fullscreen_dialog = false,
  }) {
    return MaterialPageRoute(
      builder: (context) => page,
      settings: settings,
      fullscreenDialog: fullscreen_dialog,
    );
  }

  /// Build page route with custom slide transition
  static PageRouteBuilder _build_route_with_transition(
    Widget page, {
    required RouteSettings settings,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;

        var tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        var offset_animation = animation.drive(tween);

        return SlideTransition(
          position: offset_animation,
          child: child,
        );
      },
    );
  }

  /// Build page route with fade transition
  static PageRouteBuilder _build_route_with_fade(
    Widget page, {
    required RouteSettings settings,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return PageRouteBuilder(
      settings: settings,
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
    );
  }
}

/// Coming soon placeholder screen
class _ComingSoonScreen extends StatelessWidget {
  final String title;

  const _ComingSoonScreen({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.construction,
              size: 64,
              color: Colors.orange[700],
            ),
            const SizedBox(height: 16),
            Text(
              'Coming Soon',
              style: AppTheme.heading3,
            ),
            const SizedBox(height: 8),
            Text(
              '$title is under construction',
              style: AppTheme.bodyMedium.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }
}

/// 404 Not found screen
class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red[700],
            ),
            const SizedBox(height: 16),
            Text(
              '404',
              style: AppTheme.heading1.copyWith(
                    color: Colors.red[700],
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Page Not Found',
              style: AppTheme.bodyLarge.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  RouteConstants.splash,
                  (route) => false,
                );
              },
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    );
  }
}