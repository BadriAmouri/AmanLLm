// lib/features/onboarding/presentation/screens/profile_setup_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/dimens.dart';
import '../../../../core/constants/route_constants.dart';
import '../../../../core/services/image_upload_service.dart';
import '../../providers/auth_provider.dart';
import '../widgets/onboarding_widgets.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final TextEditingController _name_controller = TextEditingController();
  final ImagePicker _image_picker = ImagePicker();
  File? _profile_image;
  String? _selected_avatar;

  final List<String> _avatar_emojis = [
    '😊', '😎', '🤓', '😇', '🥳', '🤩', 
    '😺', '🐶', '🐼', '🦊', '🦁', '🐯'
  ];

  @override
  void dispose() {
    _name_controller.dispose();
    super.dispose();
  }

  Future<void> _pick_image_from_gallery() async {
    try {
      final XFile? image = await _image_picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _profile_image = File(image.path);
          _selected_avatar = null; // Clear emoji selection
        });
      }
    } catch (e) {
      // Handle error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _pick_image_from_camera() async {
    try {
      final XFile? image = await _image_picker.pickImage(
        source: ImageSource.camera,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _profile_image = File(image.path);
          _selected_avatar = null; // Clear emoji selection
        });
      }
    } catch (e) {
      // Handle error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to take photo: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _show_image_source_dialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimens.radiusXL),
        ),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppDimens.paddingL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Choose Profile Picture',
                style: AppTheme.heading4,
              ),
              const SizedBox(height: AppDimens.spacingL),
              ListTile(
                leading: const Icon(Icons.photo_library, color: AppTheme.primaryColor),
                title: Text('Gallery', style: AppTheme.bodyMedium),
                onTap: () {
                  Navigator.pop(context);
                  _pick_image_from_gallery();
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: AppTheme.primaryColor),
                title: Text('Camera', style: AppTheme.bodyMedium),
                onTap: () {
                  Navigator.pop(context);
                  _pick_image_from_camera();
                },
              ),
              if (_profile_image != null || _selected_avatar != null)
                ListTile(
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: Text('Remove', style: AppTheme.bodyMedium.copyWith(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(context);
                    setState(() {
                      _profile_image = null;
                      _selected_avatar = null;
                    });
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _continue() async {
    final name = _name_controller.text.trim();
    
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your name'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Get the auth provider
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    // Determine avatar URL
    String? avatarUrl;
    if (_profile_image != null) {
      // For now, generate avatar URL based on name
      // TODO: Implement actual image upload if needed
      avatarUrl = ImageUploadService.generateAvatarUrl(name);
    } else if (_selected_avatar != null) {
      // Convert emoji to avatar URL
      avatarUrl = ImageUploadService.emojiToAvatarUrl(_selected_avatar!);
    } else {
      // Use default avatar based on name
      avatarUrl = ImageUploadService.generateAvatarUrl(name);
    }
    
    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(
          color: AppTheme.primaryColor,
        ),
      ),
    );
    
    // Call register API
    final success = await authProvider.register(
      fullName: name,
      avatarUrl: avatarUrl,
      // email and password are optional and can be added later
    );
    
    // Hide loading indicator
    if (mounted) Navigator.of(context).pop();
    
    if (success) {
      // Registration successful
      if (mounted) {
        Navigator.of(context).pushReplacementNamed(RouteConstants.welcome);
      }
    } else {
      // Registration failed
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authProvider.errorMessage ?? 'Registration failed'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimens.paddingL),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Back button
              Align(
                alignment: Alignment.topLeft,
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back),
                  color: AppTheme.iconPrimary,
                ),
              ),

              const SizedBox(height: AppDimens.spacingL),

              // Title
              Text(
                'Getting to know you',
                style: AppTheme.heading2.copyWith(
                  color: AppTheme.primaryColor,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimens.spacingS),

              // Subtitle
              Text(
                'Let\'s personalize your experience',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: AppDimens.spacingXXL),

              // Profile picture section
              _build_profile_picture_section(),

              const SizedBox(height: AppDimens.spacingXXL),

              // Name input
              _build_name_input(),

              const SizedBox(height: AppDimens.spacingL),

              // Avatar emoji picker
              _build_avatar_picker(),

              const SizedBox(height: AppDimens.spacingXXL),

              // Continue button
              PrimaryActionButton(
                text: 'Continue',
                on_pressed: _continue,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _build_profile_picture_section() {
    return Column(
      children: [
        GestureDetector(
          onTap: _show_image_source_dialog,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.surfaceColor,
              border: Border.all(
                color: AppTheme.primaryColor,
                width: 3,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryColor.withOpacity(0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: _build_profile_content(),
          ),
        ),
        const SizedBox(height: AppDimens.spacingM),
        TextButton.icon(
          onPressed: _show_image_source_dialog,
          icon: const Icon(Icons.camera_alt, size: 18),
          label: Text(
            _profile_image != null || _selected_avatar != null
                ? 'Change Picture'
                : 'Add Picture',
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _build_profile_content() {
    if (_profile_image != null) {
      return ClipOval(
        child: Image.file(
          _profile_image!,
          fit: BoxFit.cover,
          width: 120,
          height: 120,
        ),
      );
    } else if (_selected_avatar != null) {
      return Center(
        child: Text(
          _selected_avatar!,
          style: const TextStyle(fontSize: 60),
        ),
      );
    } else {
      return const Center(
        child: Icon(
          Icons.person_add,
          size: 50,
          color: AppTheme.iconSecondary,
        ),
      );
    }
  }

  Widget _build_name_input() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Name',
          style: AppTheme.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: AppDimens.spacingS),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceColor,
            borderRadius: BorderRadius.circular(AppDimens.radiusM),
            border: Border.all(color: AppTheme.borderColor),
          ),
          child: TextField(
            controller: _name_controller,
            decoration: InputDecoration(
              hintText: 'Enter your name',
              hintStyle: AppTheme.bodyMedium.copyWith(
                color: AppTheme.textTertiary,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(AppDimens.paddingM),
              prefixIcon: const Icon(
                Icons.person_outline,
                color: AppTheme.iconSecondary,
              ),
            ),
            style: AppTheme.bodyMedium,
            textCapitalization: TextCapitalization.words,
          ),
        ),
      ],
    );
  }

  Widget _build_avatar_picker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Or Choose an Avatar',
          style: AppTheme.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: AppDimens.spacingM),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 6,
            crossAxisSpacing: AppDimens.spacingS,
            mainAxisSpacing: AppDimens.spacingS,
          ),
          itemCount: _avatar_emojis.length,
          itemBuilder: (context, index) {
            final emoji = _avatar_emojis[index];
            final is_selected = _selected_avatar == emoji;

            return GestureDetector(
              onTap: () {
                setState(() {
                  _selected_avatar = emoji;
                  _profile_image = null; // Clear image selection
                });
              },
              child: Container(
                decoration: BoxDecoration(
                  color: is_selected
                      ? AppTheme.primaryColor.withOpacity(0.1)
                      : AppTheme.surfaceColor,
                  borderRadius: BorderRadius.circular(AppDimens.radiusM),
                  border: Border.all(
                    color: is_selected
                        ? AppTheme.primaryColor
                        : AppTheme.borderColor,
                    width: is_selected ? 2 : 1,
                  ),
                ),
                child: Center(
                  child: Text(
                    emoji,
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
