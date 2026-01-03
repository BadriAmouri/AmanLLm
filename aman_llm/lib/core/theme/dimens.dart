// lib/core/theme/dimens.dart

import 'package:flutter/material.dart';

/// Centralized dimensions and spacing constants
class AppDimens {
  AppDimens._();
  
  // ============================================================================
  // SPACING SCALE
  // ============================================================================
  
  /// Extra small spacing: 4dp
  static const double spacingXS = 4.0;
  
  /// Small spacing: 8dp
  static const double spacingS = 8.0;
  
  /// Medium spacing: 16dp (default)
  static const double spacingM = 16.0;
  
  /// Large spacing: 24dp
  static const double spacingL = 24.0;
  
  /// Extra large spacing: 32dp
  static const double spacingXL = 32.0;
  
  /// Extra extra large spacing: 48dp
  static const double spacingXXL = 48.0;
  
  /// Huge spacing: 64dp
  static const double spacingHuge = 64.0;
  
  // ============================================================================
  // PADDING CONSTANTS
  // ============================================================================
  
  /// Extra small padding: 4dp
  static const double paddingXS = 4.0;
  
  /// Small padding: 8dp
  static const double paddingS = 8.0;
  
  /// Medium padding: 16dp (default)
  static const double paddingM = 16.0;
  
  /// Large padding: 24dp
  static const double paddingL = 24.0;
  
  /// Extra large padding: 32dp
  static const double paddingXL = 32.0;
  
  /// Screen horizontal padding
  static const double screenPaddingH = 20.0;
  
  /// Screen vertical padding
  static const double screenPaddingV = 24.0;
  
  // Common EdgeInsets presets
  static const EdgeInsets paddingAllXS = EdgeInsets.all(paddingXS);
  static const EdgeInsets paddingAllS = EdgeInsets.all(paddingS);
  static const EdgeInsets paddingAllM = EdgeInsets.all(paddingM);
  static const EdgeInsets paddingAllL = EdgeInsets.all(paddingL);
  static const EdgeInsets paddingAllXL = EdgeInsets.all(paddingXL);
  
  static const EdgeInsets paddingH_M = EdgeInsets.symmetric(horizontal: paddingM);
  static const EdgeInsets paddingH_L = EdgeInsets.symmetric(horizontal: paddingL);
  static const EdgeInsets paddingV_M = EdgeInsets.symmetric(vertical: paddingM);
  static const EdgeInsets paddingV_L = EdgeInsets.symmetric(vertical: paddingL);
  
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: screenPaddingH,
    vertical: screenPaddingV,
  );
  
  // ============================================================================
  // BORDER RADIUS
  // ============================================================================
  
  /// Extra small radius: 4dp
  static const double radiusXS = 4.0;
  
  /// Small radius: 8dp
  static const double radiusS = 8.0;
  
  /// Medium radius: 12dp (default)
  static const double radiusM = 12.0;
  
  /// Large radius: 16dp
  static const double radiusL = 16.0;
  
  /// Extra large radius: 24dp
  static const double radiusXL = 24.0;
  
  /// Circular radius: 50dp (for pills)
  static const double radiusCircular = 50.0;
  
  // BorderRadius presets
  static BorderRadius get borderRadiusXS => BorderRadius.circular(radiusXS);
  static BorderRadius get borderRadiusS => BorderRadius.circular(radiusS);
  static BorderRadius get borderRadiusM => BorderRadius.circular(radiusM);
  static BorderRadius get borderRadiusL => BorderRadius.circular(radiusL);
  static BorderRadius get borderRadiusXL => BorderRadius.circular(radiusXL);
  static BorderRadius get borderRadiusCircular => BorderRadius.circular(radiusCircular);
  
  // ============================================================================
  // ICON SIZES
  // ============================================================================
  
  /// Extra small icon: 16dp
  static const double iconSizeXS = 16.0;
  
  /// Small icon: 20dp
  static const double iconSizeS = 20.0;
  
  /// Medium icon: 24dp (default)
  static const double iconSizeM = 24.0;
  
  /// Large icon: 32dp
  static const double iconSizeL = 32.0;
  
  /// Extra large icon: 48dp
  static const double iconSizeXL = 48.0;
  
  /// Huge icon: 64dp
  static const double iconSizeHuge = 64.0;
  
  // ============================================================================
  // BUTTON DIMENSIONS
  // ============================================================================
  
  /// Button height small: 40dp
  static const double buttonHeightS = 40.0;
  
  /// Button height medium: 48dp
  static const double buttonHeightM = 48.0;
  
  /// Button height large: 56dp
  static const double buttonHeightL = 56.0;
  
  /// Button minimum width
  static const double buttonMinWidth = 120.0;
  
  // ============================================================================
  // INPUT FIELD DIMENSIONS
  // ============================================================================
  
  /// Input field height
  static const double inputHeight = 56.0;
  
  /// Input field min height for multiline
  static const double inputMinHeight = 100.0;
  
  // ============================================================================
  // ELEVATION / SHADOW
  // ============================================================================
  
  /// No elevation
  static const double elevationNone = 0.0;
  
  /// Small elevation: 2dp
  static const double elevationS = 2.0;
  
  /// Medium elevation: 4dp
  static const double elevationM = 4.0;
  
  /// Large elevation: 8dp
  static const double elevationL = 8.0;
  
  /// Extra large elevation: 16dp
  static const double elevationXL = 16.0;
  
  // ============================================================================
  // DIVIDER DIMENSIONS
  // ============================================================================
  
  /// Divider thickness
  static const double dividerThickness = 1.0;
  
  /// Divider indent
  static const double dividerIndent = 16.0;
  
  // ============================================================================
  // AVATAR SIZES
  // ============================================================================
  
  /// Small avatar: 32dp
  static const double avatarSizeS = 32.0;
  
  /// Medium avatar: 48dp
  static const double avatarSizeM = 48.0;
  
  /// Large avatar: 64dp
  static const double avatarSizeL = 64.0;
  
  /// Extra large avatar: 96dp
  static const double avatarSizeXL = 96.0;
  
  // ============================================================================
  // CARD DIMENSIONS
  // ============================================================================
  
  /// Card padding
  static const EdgeInsets cardPadding = EdgeInsets.all(paddingM);
  
  /// Card margin
  static const EdgeInsets cardMargin = EdgeInsets.all(spacingS);
  
  // ============================================================================
  // APP BAR DIMENSIONS
  // ============================================================================
  
  /// App bar height
  static const double appBarHeight = 56.0;
  
  /// App bar elevation
  static const double appBarElevation = 0.0;
  
  // ============================================================================
  // BOTTOM NAV BAR DIMENSIONS
  // ============================================================================
  
  /// Bottom navigation bar height
  static const double bottomNavBarHeight = 60.0;
  
  // ============================================================================
  // IMAGE DIMENSIONS
  // ============================================================================
  
  /// Onboarding image height
  static const double onboardingImageHeight = 300.0;
  
  /// Logo size small
  static const double logoSizeS = 40.0;
  
  /// Logo size medium
  static const double logoSizeM = 60.0;
  
  /// Logo size large
  static const double logoSizeL = 100.0;
  
  // ============================================================================
  // ANIMATION DURATIONS
  // ============================================================================
  
  /// Fast animation: 200ms
  static const Duration animationFast = Duration(milliseconds: 200);
  
  /// Normal animation: 300ms
  static const Duration animationNormal = Duration(milliseconds: 300);
  
  /// Slow animation: 500ms
  static const Duration animationSlow = Duration(milliseconds: 500);
}

/// Extension for getting responsive dimensions
extension ResponsiveDimens on BuildContext {
  /// Screen width
  double get screenWidth => MediaQuery.of(this).size.width;
  
  /// Screen height
  double get screenHeight => MediaQuery.of(this).size.height;
  
  /// Check if device is mobile
  bool get isMobile => screenWidth < 600;
  
  /// Check if device is tablet
  bool get isTablet => screenWidth >= 600 && screenWidth < 900;
  
  /// Check if device is desktop
  bool get isDesktop => screenWidth >= 900;
}