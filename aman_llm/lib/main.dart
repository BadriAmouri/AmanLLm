import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/services/cache_service.dart';
import 'app/app.dart';

void main() async {
  // Ensure Flutter bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Initialize cache service
  await CacheService.init();
  
  runApp(const AmanApp());
}
