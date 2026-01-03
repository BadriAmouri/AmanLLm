# Aman App - Folder Structure Implementation Guide

## 📂 Complete Folder Structure

```
lib/
├── app/
│   ├── main.dart                          # App entry point
│   ├── app.dart                           # Root MaterialApp configuration
│   └── router.dart                        # Route management
│
├── core/
│   ├── theme/
│   │   ├── app_theme.dart                 # ✅ Main theme configuration
│   │   ├── text_styles.dart               # ✅ Typography system
│   │   └── dimens.dart                    # ✅ Spacing & dimensions
│   │
│   ├── constants/
│   │   ├── app_constants.dart             # App-wide constants
│   │   ├── asset_constants.dart           # Asset paths
│   │   └── route_constants.dart           # Route names
│   │
│   ├── utils/
│   │   ├── validators.dart                # Input validators
│   │   ├── date_formatter.dart            # Date utilities
│   │   └── navigation_helper.dart         # Navigation utilities
│   │
│   ├── services/
│   │   ├── api_client.dart                # HTTP client
│   │   ├── auth_service.dart              # Authentication
│   │   └── secure_storage_service.dart    # Secure storage
│   │
│   └── widgets/
│       ├── custom_button.dart             # Reusable buttons
│       ├── custom_text_field.dart         # Reusable inputs
│       └── loading_indicator.dart         # Loading widgets
│
├── features/
│   ├── onboarding/
│   │   ├── presentation/
│   │   │   ├── screens/
│   │   │   │   ├── splash_screen.dart     # ✅ Splash screen
│   │   │   │   ├── onboarding_screen.dart # ✅ Onboarding pages
│   │   │   │   └── welcome_screen.dart    # ✅ Welcome screen
│   │   │   │
│   │   │   ├── widgets/
│   │   │   │   └── onboarding_widgets.dart # ✅ Reusable widgets
│   │   │   │
│   │   │   └── providers/
│   │   │       └── onboarding_provider.dart # State management
│   │   │
│   │   └── services/
│   │       ├── entities/
│   │       │   └── onboarding_data.dart    # Onboarding data models
│   │       │
│   │       └── use_cases/
│   │           └── check_first_launch_use_case.dart
│   │
│   ├── chat/
│   │   ├── presentation/
│   │   │   ├── screens/
│   │   │   │   └── chat_screen.dart        # 📝 TODO: Chat interface
│   │   │   ├── widgets/
│   │   │   │   ├── message_bubble.dart     # 📝 TODO
│   │   │   │   └── chat_input.dart         # 📝 TODO
│   │   │   └── providers/
│   │   │       └── chat_provider.dart      # 📝 TODO
│   │   │
│   │   └── services/
│   │       ├── entities/
│   │       │   └── message.dart
│   │       ├── repositories/
│   │       │   └── chat_repository.dart
│   │       └── use_cases/
│   │           └── send_message_use_case.dart
│   │
│   └── Models/                             # Shared data models
│       ├── user_model.dart
│       └── api_response_model.dart
│
└── assets/
    ├── images/
    │   ├── onboarding_1.png               # 📝 TODO: Add images
    │   ├── onboarding_2.png
    │   ├── onboarding_3.png
    │   └── logo.png
    │
    └── fonts/
        └── (your custom fonts)             # 📝 TODO: Add fonts

```

## ✅ Files Already Created

1. **core/theme/app_theme.dart** - Complete theme system
2. **core/theme/text_styles.dart** - Typography definitions
3. **core/theme/dimens.dart** - Spacing and dimensions
4. **features/onboarding/presentation/screens/splash_screen.dart** - Splash screen
5. **features/onboarding/presentation/screens/welcome_screen.dart** - Welcome screen
6. **features/onboarding/presentation/widgets/onboarding_widgets.dart** - Reusable widgets

## 📝 Implementation Steps

### Step 1: Set Up Project Structure
```bash
# Create folder structure
mkdir -p lib/app
mkdir -p lib/core/{theme,constants,utils,services,widgets}
mkdir -p lib/features/onboarding/presentation/{screens,widgets,providers}
mkdir -p lib/features/onboarding/services/{entities,use_cases}
mkdir -p lib/features/Models
mkdir -p assets/{images,fonts}
```

### Step 2: Add Dependencies
Update your `pubspec.yaml`:

```yaml
name: aman_app
description: AI Chat Application

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  
  # State Management
  flutter_bloc: ^8.1.3
  
  # Navigation
  go_router: ^13.0.0
  
  # Storage
  shared_preferences: ^2.2.2
  flutter_secure_storage: ^9.0.0
  
  # HTTP & API
  dio: ^5.4.0
  
  # UI
  flutter_svg: ^2.0.9
  cached_network_image: ^3.3.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0

flutter:
  uses-material-design: true
  
  assets:
    - assets/images/
    - assets/fonts/
  
  fonts:
    - family: SF Pro Display
      fonts:
        - asset: assets/fonts/SF-Pro-Display-Regular.otf
        - asset: assets/fonts/SF-Pro-Display-Medium.otf
          weight: 500
        - asset: assets/fonts/SF-Pro-Display-Semibold.otf
          weight: 600
        - asset: assets/fonts/SF-Pro-Display-Bold.otf
          weight: 700
```

### Step 3: Create Main Entry Point

**lib/app/main.dart:**
```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  
  runApp(const AmanApp());
}
```

**lib/app/app.dart:**
```dart
import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../features/onboarding/presentation/screens/splash_screen.dart';

class AmanApp extends StatelessWidget {
  const AmanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aman',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
```

### Step 4: Add Image Assets

Place your onboarding images in:
- `assets/images/onboarding_1.png`
- `assets/images/onboarding_2.png`
- `assets/images/onboarding_3.png`

### Step 5: Update Constants

**lib/core/constants/asset_constants.dart:**
```dart
class AssetConstants {
  AssetConstants._();
  
  // Images
  static const String onboarding1 = 'assets/images/onboarding_1.png';
  static const String onboarding2 = 'assets/images/onboarding_2.png';
  static const String onboarding3 = 'assets/images/onboarding_3.png';
  static const String logo = 'assets/images/logo.png';
}
```

**lib/core/constants/route_constants.dart:**
```dart
class RouteConstants {
  RouteConstants._();
  
  static const String splash = '/';
  static const String onboarding = '/onboarding';
  static const String welcome = '/welcome';
  static const String home = '/home';
  static const String chat = '/chat';
}
```

## 🎨 Design System Summary

### Colors
- Primary: `#C2185B` (Deep Pink/Magenta)
- Background: `#F5F5F5` (Light Gray)
- Surface: `#FFFFFF` (White)
- Text Primary: `#212121`
- Text Secondary: `#757575`

### Typography Scale
- Heading 1: 32px, Bold (700)
- Heading 2: 28px, Bold (700)
- Heading 3: 24px, SemiBold (600)
- Body Large: 16px, Regular (400)
- Body Medium: 14px, Regular (400)
- Body Small: 12px, Regular (400)

### Spacing Scale
- XS: 4dp
- S: 8dp
- M: 16dp (default)
- L: 24dp
- XL: 32dp
- XXL: 48dp

### Border Radius
- S: 8dp
- M: 12dp (default)
- L: 16dp
- XL: 24dp
- Circular: 50dp

## 🚀 Next Steps

1. ✅ Theme system complete
2. ✅ Splash & Onboarding screens complete
3. 📝 TODO: Create chat interface screens
4. 📝 TODO: Implement main navigation
5. 📝 TODO: Add state management with BLoC
6. 📝 TODO: Integrate API services
7. 📝 TODO: Add local storage

## 📱 Screen Flow

```
Splash Screen (2.5s)
    ↓
Onboarding Screens (3 pages)
    ↓
Welcome Screen
    ↓
Main App (Chat Interface)
```

## 💡 Tips

1. **Use snake_case** for variables and file names
2. **Use PascalCase** for class names
3. **Use camelCase** for function names
4. **Follow Clean Architecture** - keep business logic separate from UI
5. **Document public classes** and methods
6. **Test on multiple devices** to ensure responsive design

## 🔧 Running the App

```bash
# Get dependencies
flutter pub get

# Run the app
flutter run

# Build for release
flutter build apk --release  # Android
flutter build ios --release  # iOS
```

---

**Questions or need help?** Feel free to ask!