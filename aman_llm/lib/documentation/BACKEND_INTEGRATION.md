# Backend Integration Documentation

## Overview
This document explains how the Aman LLM app integrates with the backend API for user authentication and profile setup.

## Architecture

```
lib/
├── core/
│   ├── constants/
│   │   └── api_constants.dart          # API endpoints and configuration
│   └── services/
│       ├── cache_service.dart          # SharedPreferences wrapper
│       └── image_upload_service.dart   # Image upload and avatar generation
├── features/
│   └── onboarding/
│       ├── providers/
│       │   └── auth_provider.dart      # State management for auth
│       └── services/
│           └── auth_service.dart       # API calls for authentication
```

## Setup Instructions

### 1. Install Dependencies

Run the following command to install required packages:

```bash
flutter pub get
```

Required dependencies:
- `http: ^1.2.0` - HTTP requests
- `shared_preferences: ^2.2.2` - Local storage
- `provider: ^6.1.1` - State management
- `image_picker: ^1.0.7` - Image selection

### 2. Configure Base URL

Update the base URL in `lib/core/constants/api_constants.dart`:

```dart
static const String baseUrl = 'http://your-server-url:port';
```

For local development:
- Android Emulator: `http://10.0.2.2:3000`
- iOS Simulator: `http://localhost:3000`
- Physical Device: `http://YOUR_IP_ADDRESS:3000`

## API Integration

### Registration API

**Endpoint:** `POST /api/auth/register`

**Request Body:**
```json
{
  "email": "user@example.com",        // Optional
  "password": "SecurePass123!",       // Optional
  "full_name": "User Name",           // Required
  "avatar_url": "https://..."         // Optional
}
```

**Response (201 Created):**
```json
{
  "message": "User registered successfully",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "uuid",
    "email": "user@example.com",
    "full_name": "User Name",
    "avatar_url": "https://..."
  }
}
```

## Data Flow

### Profile Setup Flow

1. **User Input**
   - User enters name
   - User selects avatar (emoji or image)

2. **Avatar Processing**
   ```dart
   String avatarUrl;
   if (selectedEmoji != null) {
     avatarUrl = ImageUploadService.emojiToAvatarUrl(selectedEmoji);
   } else {
     avatarUrl = ImageUploadService.generateAvatarUrl(userName);
   }
   ```

3. **API Call**
   ```dart
   final success = await authProvider.register(
     fullName: name,
     avatarUrl: avatarUrl,
   );
   ```

4. **Data Caching**
   - JWT token saved to SharedPreferences
   - User data (id, name, email, avatar) cached locally
   - Login state updated

5. **Navigation**
   - Success: Navigate to Welcome Screen
   - Error: Show error message

## Cache Service

### Stored Data

The app caches the following data locally:

```dart
// Authentication
- auth_token: String          // JWT token
- is_logged_in: bool         // Login state

// User Data
- user_id: String            // User UUID
- user_email: String?        // User email (optional)
- user_name: String          // User full name
- user_avatar: String?       // Avatar URL (optional)

// App State
- has_seen_onboarding: bool  // Onboarding completion
```

### Usage Examples

```dart
// Save user data
await CacheService.saveUserData(
  userId: '123',
  name: 'John Doe',
  avatarUrl: 'https://...',
);

// Get auth token
String? token = CacheService.getAuthToken();

// Check login state
bool isLoggedIn = CacheService.isLoggedIn();

// Clear user data (logout)
await CacheService.clearUserData();
```

## Provider Usage

### AuthProvider

The `AuthProvider` manages authentication state using the Provider pattern.

```dart
// In widget
final authProvider = Provider.of<AuthProvider>(context);

// Register user
await authProvider.register(
  fullName: 'John Doe',
  avatarUrl: 'https://...',
);

// Check state
bool isLoading = authProvider.isLoading;
String? error = authProvider.errorMessage;
UserModel? user = authProvider.user;
```

## Avatar System

### DiceBear Integration

The app uses [DiceBear API](https://dicebear.com/) for generating avatar URLs:

```dart
// Generate avatar from name
String avatarUrl = ImageUploadService.generateAvatarUrl('John Doe');
// Returns: https://api.dicebear.com/7.x/avataaars/svg?seed=JohnDoe

// Generate avatar from emoji
String avatarUrl = ImageUploadService.emojiToAvatarUrl('😊');
// Returns: https://api.dicebear.com/7.x/avataaars/svg?seed=emoji128522
```

### Image Upload (Optional)

If you want to upload actual images:

1. Implement backend endpoint for image upload
2. Update `ImageUploadService.uploadImage()` with your endpoint
3. Modify profile setup to call upload service

## Error Handling

### AuthException

Custom exception class for authentication errors:

```dart
try {
  await authProvider.register(...);
} on AuthException catch (e) {
  print('Error: ${e.message}');
  print('Status: ${e.statusCode}');
}
```

### Common Errors

| Status Code | Error | Solution |
|------------|-------|----------|
| 400 | Bad Request | Check request body format |
| 401 | Unauthorized | Check API credentials |
| 409 | Conflict | User already exists |
| 500 | Server Error | Check backend logs |
| 0 | Network Error | Check connection/base URL |

## Testing

### Test Registration

```dart
// In your test or main function
final authService = AuthService();

try {
  final response = await authService.register(
    fullName: 'Test User',
    avatarUrl: 'https://api.dicebear.com/7.x/avataaars/svg?seed=Test',
  );
  
  print('Token: ${response.token}');
  print('User: ${response.user.fullName}');
} catch (e) {
  print('Error: $e');
}
```

## Security Notes

1. **JWT Storage**: Tokens are stored in SharedPreferences (encrypted on iOS, plain on Android)
2. **HTTPS**: Always use HTTPS in production
3. **Token Expiry**: Implement token refresh logic
4. **Sensitive Data**: Never store passwords locally

## Next Steps

1. **Implement Login**: Create login screen and service
2. **Token Refresh**: Handle token expiration
3. **Image Upload**: If needed, implement actual image upload
4. **Logout**: Implement logout functionality
5. **Profile Edit**: Allow users to update their profile

## Troubleshooting

### "Failed to connect to server"

- Check base URL in `api_constants.dart`
- Verify backend is running
- Check network permissions (Android manifest)

### "Registration failed"

- Check backend logs
- Verify request body format
- Ensure all required fields are provided

### "CacheService not initialized"

- Ensure `CacheService.init()` is called in `main.dart` before `runApp()`

## API Constants Reference

Update these in `lib/core/constants/api_constants.dart`:

```dart
class ApiConstants {
  static const String baseUrl = 'YOUR_BASE_URL';
  static const String register = '/api/auth/register';
  static const Duration timeoutDuration = Duration(seconds: 30);
}
```
