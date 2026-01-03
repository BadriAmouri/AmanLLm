// lib/features/onboarding/presentation/screens/onboarding_screen.dart

import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/dimens.dart';
import '../../../../core/constants/asset_constants.dart';
import '../../../../core/constants/route_constants.dart';
import '../widgets/onboarding_widgets.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _page_controller = PageController();
  int _current_page = 0;

  // Onboarding pages data
  final List<OnboardingPageData> _pages = [
    OnboardingPageData(
      title: 'Unlock the Power\nOf Future AI',
      description: 'Chat with the smartest AI Future\nExperience power of AI with us',
      image_asset: AssetConstants.onboarding1,
    ),
    OnboardingPageData(
      title: 'Chat With Your\nFavourite Ai',
      description: 'Chat with the smartest AI Future\nExperience power of AI with us',
      image_asset: AssetConstants.onboarding2,
    ),
    OnboardingPageData(
      title: 'Boost Your Mind\nPower with Ai',
      description: 'Chat with the smartest AI Future\nExperience power of AI with us',
      image_asset: AssetConstants.onboarding3,
    ),
  ];

  @override
  void dispose() {
    _page_controller.dispose();
    super.dispose();
  }

  void _on_page_changed(int page) {
    setState(() {
      _current_page = page;
    });
  }

  void _next_page() {
    if (_current_page < _pages.length - 1) {
      _page_controller.nextPage(
        duration: AppDimens.animationNormal,
        curve: Curves.easeInOut,
      );
    } else {
      _navigate_to_profile_setup();
    }
  }

  void _previous_page() {
    if (_current_page > 0) {
      _page_controller.previousPage(
        duration: AppDimens.animationNormal,
        curve: Curves.easeInOut,
      );
    }
  }

  void _navigate_to_profile_setup() {
    Navigator.of(context).pushReplacementNamed(
      RouteConstants.profileSetup,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Skip button
            Padding(
              padding: const EdgeInsets.all(AppDimens.paddingM),
              child: Align(
                alignment: Alignment.topRight,
                child: OnboardingSkipButton(
                  on_pressed: _navigate_to_profile_setup,
                ),
              ),
            ),

            // Page view
            Expanded(
              child: PageView.builder(
                controller: _page_controller,
                onPageChanged: _on_page_changed,
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  return _OnboardingPage(
                    page_data: _pages[index],
                  );
                },
              ),
            ),

            // Page indicators
            OnboardingPageIndicator(
              page_count: _pages.length,
              current_page: _current_page,
            ),
            const SizedBox(height: AppDimens.spacingL),

            // Navigation buttons
            OnboardingNavigationButtons(
              can_go_back: _current_page > 0,
              on_previous: _previous_page,
              on_next: _next_page,
            ),
            const SizedBox(height: AppDimens.spacingXL),
          ],
        ),
      ),
    );
  }
}

/// Individual onboarding page widget
class _OnboardingPage extends StatelessWidget {
  final OnboardingPageData page_data;

  const _OnboardingPage({
    required this.page_data,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingL),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Image container
          Container(
            height: AppDimens.onboardingImageHeight,
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(AppDimens.radiusXL),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppDimens.radiusXL),
              child: _build_image(),
            ),
          ),
          const SizedBox(height: AppDimens.spacingXXL),

          // Title
          Text(
            page_data.title,
            style: AppTheme.heading2.copyWith(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.w700,
              fontSize: 30,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimens.spacingM),

          // Description
          Text(
            page_data.description,
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.textSecondary,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _build_image() {
    // Try to load the image, fallback to placeholder if not found
    return Image.asset(
      page_data.image_asset,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        // Fallback placeholder when image is not available
        return Container(
          color: Colors.grey[900],
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.image_outlined,
                  size: 64,
                  color: Colors.grey[600],
                ),
                const SizedBox(height: 8),
                Text(
                  'Add image:\n${page_data.image_asset}',
                  style: AppTheme.bodySmall.copyWith(
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Onboarding page data model
class OnboardingPageData {
  final String title;
  final String description;
  final String image_asset;

  OnboardingPageData({
    required this.title,
    required this.description,
    required this.image_asset,
  });
}