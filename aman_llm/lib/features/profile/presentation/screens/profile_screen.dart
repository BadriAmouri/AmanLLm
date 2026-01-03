// lib/features/profile/presentation/screens/profile_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/dimens.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../core/utils/avatar_utils.dart';
import '../../../../core/utils/logger.dart';
import '../../../onboarding/providers/auth_provider.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    // Load user data from cache when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AuthProvider>().loadUserFromCache();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.surfaceColor,
        elevation: 0,
        
        title: Text(
          'Profile',
          style: AppTheme.heading3,
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: AppDimens.spacingXL),
          
          // Profile header
          _build_profile_header(context),
          
          const SizedBox(height: AppDimens.spacingXXL),
          
          // Preferences option
          _build_preferences_tile(context),
          
          const Spacer(),
        ],
      ),
    );
  }

  Widget _build_profile_header(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final user = authProvider.user;
        final userName = user?.fullName ?? 'User';
        final userEmail = user?.email;
        final avatarUrl = user?.avatarUrl;

        return Column(
          children: [
            // Avatar with online indicator
            Stack(
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.grey[200],
                    border: Border.all(
                      color: AppTheme.borderColor,
                      width: 2,
                    ),
                  ),
                  // Content: image, emoji, or placeholder
                  child: ClipOval(
                    child: _buildAvatarContent(avatarUrl),
                  ),
                ),
                Positioned(
                  bottom: 5,
                  right: 5,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: AppTheme.successColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppTheme.backgroundColor,
                        width: 3,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.spacingM),
            
            // Name
            Text(
              userName,
              style: AppTheme.heading3.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppDimens.spacingXS),
            
            // Email (only show if not null)
            if (userEmail != null && userEmail.isNotEmpty)
              Text(
                userEmail,
                style: AppTheme.bodySmall.copyWith(
                  color: AppTheme.textSecondary,
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildAvatarContent(String? avatarUrl) {
    Logger.debug('Building avatar content with URL: $avatarUrl');
    
    if (avatarUrl == null || avatarUrl.isEmpty) {
      // No avatar - show placeholder icon
      Logger.debug('No avatar URL - showing placeholder');
      return const Icon(
        Icons.person,
        size: 60,
        color: Colors.grey,
      );
    }

    // Check if it's a URL using our utility
    if (AvatarUtils.isUrl(avatarUrl)) {
      // Check if it's an SVG URL
      if (avatarUrl.endsWith('.svg') || avatarUrl.contains('/svg?')) {
        // It's an SVG - use SvgPicture
        Logger.debug('Loading SVG image from: $avatarUrl');
        return SvgPicture.network(
          avatarUrl,
          fit: BoxFit.cover,
          placeholderBuilder: (context) => const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppTheme.primaryColor,
            ),
          ),
        );
      } else {
        // It's a regular image (PNG, JPG, etc.) - use Image.network
        Logger.debug('Loading raster image from: $avatarUrl');
        return Image.network(
          avatarUrl,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            // If image fails to load, show placeholder
            Logger.error('Failed to load avatar image: $error');
            return const Icon(
              Icons.person,
              size: 60,
              color: Colors.grey,
            );
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) {
              Logger.debug('Avatar image loaded successfully');
              return child;
            }
            Logger.debug('Loading avatar image...');
            return const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppTheme.primaryColor,
              ),
            );
          },
        );
      }
    } else if (AvatarUtils.isEmoji(avatarUrl)) {
      // It's an emoji - display as text
      Logger.debug('Displaying emoji avatar: $avatarUrl');
      return Center(
        child: Text(
          avatarUrl,
          style: const TextStyle(fontSize: 60),
        ),
      );
    } else {
      // Unknown format - show placeholder
      Logger.warning('Unknown avatar format: $avatarUrl');
      return const Icon(
        Icons.person,
        size: 60,
        color: Colors.grey,
      );
    }
  }

  Widget _build_preferences_tile(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingL),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const PreferenceScreen(),
            ),
          );
        },
        borderRadius: BorderRadius.circular(AppDimens.radiusM),
        child: Container(
          padding: const EdgeInsets.all(AppDimens.paddingM),
          decoration: BoxDecoration(
            color: AppTheme.surfaceColor,
            borderRadius: BorderRadius.circular(AppDimens.radiusM),
            border: Border.all(color: AppTheme.borderColor),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppDimens.paddingS),
                decoration: BoxDecoration(
                  color: AppTheme.backgroundColor,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.settings,
                  size: 24,
                  color: AppTheme.iconPrimary,
                ),
              ),
              const SizedBox(width: AppDimens.spacingM),
              Expanded(
                child: Text(
                  'Preferences',
                  style: AppTheme.bodyLarge.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: AppTheme.iconSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// PREFERENCE SCREEN
// ============================================================================

class PreferenceScreen extends StatelessWidget {
  const PreferenceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.surfaceColor,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back),
          color: AppTheme.iconPrimary,
        ),
        title: Text(
          'Preference',
          style: AppTheme.heading3,
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingL),
        child: Column(
          children: [
            const SizedBox(height: AppDimens.spacingL),
            
            // Account Information
            _build_preference_item(
              context,
              icon: Icons.person_outline,
              title: 'Account Information',
              subtitle: 'Change your Account information',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const EditInformationScreen(),
                  ),
                );
              },
            ),
            
            const SizedBox(height: AppDimens.spacingL),
            
            // Password
            _build_preference_item(
              context,
              icon: Icons.visibility_outlined,
              title: 'Password',
              subtitle: 'Change your Password',
              onTap: () {
                // Navigate to change password
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _build_preference_item(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppDimens.radiusM),
      child: Container(
        padding: const EdgeInsets.all(AppDimens.paddingM),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(AppDimens.radiusM),
          border: Border.all(color: AppTheme.borderColor),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppDimens.paddingM),
              decoration: BoxDecoration(
                color: AppTheme.backgroundColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 24,
                color: AppTheme.iconPrimary,
              ),
            ),
            const SizedBox(width: AppDimens.spacingM),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// EDIT INFORMATION SCREEN
// ============================================================================

class EditInformationScreen extends StatefulWidget {
  const EditInformationScreen({super.key});

  @override
  State<EditInformationScreen> createState() => _EditInformationScreenState();
}

class _EditInformationScreenState extends State<EditInformationScreen> {
  final TextEditingController _name_controller = TextEditingController();
  final TextEditingController _email_controller = TextEditingController();
  final TextEditingController _password_controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Pre-fill with existing data from cache
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      final user = authProvider.user;
      
      if (user != null) {
        _name_controller.text = user.fullName;
        _email_controller.text = user.email ?? '';
      }
    });
  }

  @override
  void dispose() {
    _name_controller.dispose();
    _email_controller.dispose();
    _password_controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.surfaceColor,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back),
          color: AppTheme.iconPrimary,
        ),
        title: Text(
          'Edit Information',
          style: AppTheme.heading3,
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppDimens.paddingL),
        child: Column(
          children: [
            const SizedBox(height: AppDimens.spacingXL),
            
            // Full Name field
            _build_input_field(
              controller: _name_controller,
              icon: Icons.person_outline,
              hint: 'FULL NAME',
            ),
            
            const SizedBox(height: AppDimens.spacingM),
            
            // Email field
            _build_input_field(
              controller: _email_controller,
              icon: Icons.email_outlined,
              hint: 'EMAIL',
            ),
            
            const SizedBox(height: AppDimens.spacingM),
            
            // Password field
            _build_input_field(
              controller: _password_controller,
              icon: Icons.lock_outline,
              hint: 'PASSWORD',
              is_password: true,
            ),
            
            const SizedBox(height: AppDimens.spacingXL),
            
            // Save changes button
            SizedBox(
              width: double.infinity,
              height: AppDimens.buttonHeightL,
              child: ElevatedButton(
                onPressed: () {
                  // Save changes
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Changes saved successfully'),
                    ),
                  );
                  Navigator.of(context).pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimens.radiusM),
                  ),
                ),
                child: Text(
                  'SAVE CHANGES',
                  style: AppTheme.buttonLarge.copyWith(
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _build_input_field({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    bool is_password = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.paddingM,
        vertical: AppDimens.paddingS,
      ),
      decoration: BoxDecoration(
        color: AppTheme.cardBackground,
        borderRadius: BorderRadius.circular(AppDimens.radiusM),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: AppTheme.iconSecondary,
          ),
          const SizedBox(width: AppDimens.spacingM),
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: is_password,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: AppTheme.bodySmall.copyWith(
                  color: AppTheme.textTertiary,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w600,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              style: AppTheme.bodyMedium,
            ),
          ),
          Icon(
            Icons.edit_outlined,
            size: 20,
            color: AppTheme.iconSecondary,
          ),
        ],
      ),
    );
  }
}