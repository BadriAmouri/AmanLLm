// lib/features/onboarding/presentation/screens/splash_screen.dart

import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/dimens.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../core/services/cache_service.dart';
import '../../../../core/utils/logger.dart';
import '../widgets/onboarding_widgets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animation_controller;
  late Animation<double> _fade_animation;
  late Animation<double> _scale_animation;

  @override
  void initState() {
    super.initState();
    _init_animations();
    _navigate_to_next_screen();
  }

  void _init_animations() {
    _animation_controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _fade_animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animation_controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeIn),
      ),
    );

    _scale_animation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
        parent: _animation_controller,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
      ),
    );

    _animation_controller.forward();
  }

  Future<void> _navigate_to_next_screen() async {
    await Future.delayed(const Duration(milliseconds: 2500));
    
    if (mounted) {
      // Check if user has completed profile setup
      final isFirstTime = CacheService.isFirstTime();
      final hasSeenOnboarding = CacheService.hasSeenOnboarding();
      
      Logger.info('Checking navigation: isFirstTime=$isFirstTime, hasSeenOnboarding=$hasSeenOnboarding');
      
      String nextRoute;
      
      if (isFirstTime) {
        // User has completed profile setup, go directly to chat
        Logger.success('User has completed setup, navigating to chat screen');
        nextRoute = RouteConstants.welcome;
      } else if (hasSeenOnboarding) {
        // User has seen onboarding but not completed profile setup
        Logger.info('User has seen onboarding, navigating to profile setup');
        nextRoute = RouteConstants.profileSetup;
      } else {
        // First time user, show onboarding
        Logger.info('First time user, showing onboarding');
        nextRoute = RouteConstants.onboarding;
      }
      
      Navigator.of(context).pushReplacementNamed(nextRoute);
    }
  }

  @override
  void dispose() {
    _animation_controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: Center(
        child: AnimatedBuilder(
          animation: _animation_controller,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fade_animation,
              child: ScaleTransition(
                scale: _scale_animation,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo
                    const AmanLogo(size: AppDimens.logoSizeL),
                    const SizedBox(height: AppDimens.spacingL),
                    
                    // App name
                    Text(
                      'Aman',
                      style: AppTheme.heading1.copyWith(
                        color: AppTheme.primaryColor,
                        fontSize: 40,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppDimens.spacingS),
                    
                    
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}