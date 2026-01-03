// lib/core/theme/text_styles.dart

import 'package:flutter/material.dart';
import 'app_theme.dart';

/// Centralized text styles following the design system
class AppTextStyles {
  AppTextStyles._();
  
  // ============================================================================
  // DISPLAY STYLES (Large prominent text)
  // ============================================================================
  
  static const TextStyle displayLarge = TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontSize: 36.0,
    fontWeight: FontWeight.w700,
    color: AppTheme.textPrimary,
    height: 1.2,
  );
  
  static const TextStyle displayMedium = TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontSize: 32.0,
    fontWeight: FontWeight.w700,
    color: AppTheme.textPrimary,
    height: 1.2,
  );
  
  // ============================================================================
  // HEADING STYLES
  // ============================================================================
  
  static const TextStyle h1 = TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontSize: 28.0,
    fontWeight: FontWeight.w700,
    color: AppTheme.textPrimary,
    height: 1.25,
  );
  
  static const TextStyle h2 = TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontSize: 24.0,
    fontWeight: FontWeight.w600,
    color: AppTheme.textPrimary,
    height: 1.3,
  );
  
  static const TextStyle h3 = TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontSize: 20.0,
    fontWeight: FontWeight.w600,
    color: AppTheme.textPrimary,
    height: 1.3,
  );
  
  static const TextStyle h4 = TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontSize: 18.0,
    fontWeight: FontWeight.w600,
    color: AppTheme.textPrimary,
    height: 1.4,
  );
  
  // ============================================================================
  // BODY TEXT STYLES
  // ============================================================================
  
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontSize: 16.0,
    fontWeight: FontWeight.w400,
    color: AppTheme.textPrimary,
    height: 1.5,
    letterSpacing: 0.15,
  );
  
  static const TextStyle bodyLargeBold = TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontSize: 16.0,
    fontWeight: FontWeight.w600,
    color: AppTheme.textPrimary,
    height: 1.5,
    letterSpacing: 0.15,
  );
  
  static const TextStyle bodyMedium = TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontSize: 14.0,
    fontWeight: FontWeight.w400,
    color: AppTheme.textPrimary,
    height: 1.5,
    letterSpacing: 0.25,
  );
  
  static const TextStyle bodyMediumBold = TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontSize: 14.0,
    fontWeight: FontWeight.w600,
    color: AppTheme.textPrimary,
    height: 1.5,
    letterSpacing: 0.25,
  );
  
  static const TextStyle bodySmall = TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontSize: 12.0,
    fontWeight: FontWeight.w400,
    color: AppTheme.textSecondary,
    height: 1.5,
    letterSpacing: 0.4,
  );
  
  // ============================================================================
  // CAPTION & LABEL STYLES
  // ============================================================================
  
  static const TextStyle caption = TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontSize: 12.0,
    fontWeight: FontWeight.w400,
    color: AppTheme.textSecondary,
    height: 1.4,
    letterSpacing: 0.4,
  );
  
  static const TextStyle captionBold = TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontSize: 12.0,
    fontWeight: FontWeight.w600,
    color: AppTheme.textSecondary,
    height: 1.4,
    letterSpacing: 0.4,
  );
  
  static const TextStyle overline = TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontSize: 10.0,
    fontWeight: FontWeight.w500,
    color: AppTheme.textTertiary,
    height: 1.6,
    letterSpacing: 1.5,
  );
  
  // ============================================================================
  // BUTTON TEXT STYLES
  // ============================================================================
  
  static const TextStyle buttonLarge = TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontSize: 16.0,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 1.2,
    letterSpacing: 0.5,
  );
  
  static const TextStyle buttonMedium = TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontSize: 14.0,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 1.2,
    letterSpacing: 0.5,
  );
  
  static const TextStyle buttonSmall = TextStyle(
    fontFamily: AppTheme.fontFamily,
    fontSize: 12.0,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 1.2,
    letterSpacing: 0.5,
  );
  
  // ============================================================================
  // HELPER METHODS
  // ============================================================================
  
  /// Returns primary color variant
  static TextStyle withPrimaryColor(TextStyle style) {
    return style.copyWith(color: AppTheme.primaryColor);
  }
  
  /// Returns secondary color variant
  static TextStyle withSecondaryColor(TextStyle style) {
    return style.copyWith(color: AppTheme.textSecondary);
  }
  
  /// Returns white color variant
  static TextStyle withWhiteColor(TextStyle style) {
    return style.copyWith(color: Colors.white);
  }
  
  /// Returns error color variant
  static TextStyle withErrorColor(TextStyle style) {
    return style.copyWith(color: AppTheme.errorColor);
  }
}