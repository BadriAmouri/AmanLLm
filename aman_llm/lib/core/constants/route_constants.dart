// lib/core/constants/route_constants.dart

/// Centralized route name constants
class RouteConstants {
  RouteConstants._();

  // ============================================================================
  // ONBOARDING ROUTES
  // ============================================================================
  
  /// Splash screen route
  static const String splash = '/';
  
  /// Onboarding screens route
  static const String onboarding = '/onboarding';
  
  /// Profile setup screen route
  static const String profileSetup = '/profile-setup';
  
  /// Welcome screen route
  static const String welcome = '/welcome';
  
  // ============================================================================
  // MAIN APP ROUTES
  // ============================================================================
  
  /// Home/Main screen route
  static const String home = '/home';
  
  /// Chat screen route
  static const String chat = '/chat';
  
  /// Chat detail with ID parameter
  static const String chatDetail = '/chat/:id';
  
  // ============================================================================
  // PROFILE ROUTES
  // ============================================================================
  
  /// Profile screen route
  static const String profile = '/profile';
  
  /// Settings screen route
  static const String settings = '/settings';
  
  /// Edit profile route
  static const String editProfile = '/edit-profile';
  
  // ============================================================================
  // HISTORY ROUTES
  // ============================================================================
  
  /// Chat history route
  static const String history = '/history';
  
  // ============================================================================
  // AUTH ROUTES (if needed in future)
  // ============================================================================
  
  /// Login screen route
  static const String login = '/login';
  
  /// Sign up screen route
  static const String signUp = '/sign-up';
  
  /// Forgot password route
  static const String forgotPassword = '/forgot-password';
}