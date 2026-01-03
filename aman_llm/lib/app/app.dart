// lib/app/app.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../core/constants/route_constants.dart';
import '../features/onboarding/providers/auth_provider.dart';
import '../features/chat/providers/chat_provider.dart';
import '../features/chat/providers/message_provider.dart';
import 'router.dart';

/// Main application widget
class AmanApp extends StatelessWidget {
  const AmanApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Set system UI overlay style
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => MessageProvider()),
        // Add more providers here as needed
      ],
      child: MaterialApp(
        title: 'Aman',
        debugShowCheckedModeBanner: false,
        
        // Theme
        theme: AppTheme.lightTheme,
        
        // Routing
        initialRoute: RouteConstants.splash,
        onGenerateRoute: AppRouter.generate_route,
        
        // Navigation observers for tracking
        // navigatorObservers: [
        //   // Add analytics or logging observers here
        // ],
      ),
    );
  }
}
