// lib/features/settings/presentation/screens/settings_screen.dart

import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/dimens.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications_enabled = true;
  bool _sound_enabled = true;
  bool _vibration_enabled = true;
  bool _dark_mode = false;
  bool _auto_save_chats = true;
  bool _send_analytics = false;
  String _selected_language = 'English';
  String _selected_model = 'GPT-4';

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
          'Settings',
          style: AppTheme.heading3,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimens.paddingL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // General Settings
            _build_section(
              title: 'General',
              children: [
                _build_switch_tile(
                  icon: Icons.notifications_outlined,
                  title: 'Notifications',
                  subtitle: 'Enable push notifications',
                  value: _notifications_enabled,
                  onChanged: (value) {
                    setState(() {
                      _notifications_enabled = value;
                    });
                  },
                ),
                _build_switch_tile(
                  icon: Icons.volume_up_outlined,
                  title: 'Sound',
                  subtitle: 'Enable notification sounds',
                  value: _sound_enabled,
                  onChanged: (value) {
                    setState(() {
                      _sound_enabled = value;
                    });
                  },
                ),
                _build_switch_tile(
                  icon: Icons.vibration,
                  title: 'Vibration',
                  subtitle: 'Vibrate on notifications',
                  value: _vibration_enabled,
                  onChanged: (value) {
                    setState(() {
                      _vibration_enabled = value;
                    });
                  },
                ),
              ],
            ),

            const SizedBox(height: AppDimens.spacingL),

            // Appearance Settings
            _build_section(
              title: 'Appearance',
              children: [
                _build_switch_tile(
                  icon: Icons.dark_mode_outlined,
                  title: 'Dark Mode',
                  subtitle: 'Use dark theme',
                  value: _dark_mode,
                  onChanged: (value) {
                    setState(() {
                      _dark_mode = value;
                    });
                  },
                ),
                _build_selection_tile(
                  icon: Icons.language,
                  title: 'Language',
                  subtitle: _selected_language,
                  onTap: () => _show_language_dialog(),
                ),
                _build_selection_tile(
                  icon: Icons.text_fields,
                  title: 'Font Size',
                  subtitle: 'Medium',
                  onTap: () => _show_font_size_dialog(),
                ),
              ],
            ),

            const SizedBox(height: AppDimens.spacingL),

            // Chat Settings
            _build_section(
              title: 'Chat',
              children: [
                _build_selection_tile(
                  icon: Icons.psychology,
                  title: 'AI Model',
                  subtitle: _selected_model,
                  onTap: () => _show_model_dialog(),
                ),
                _build_switch_tile(
                  icon: Icons.save_outlined,
                  title: 'Auto-save Chats',
                  subtitle: 'Automatically save chat history',
                  value: _auto_save_chats,
                  onChanged: (value) {
                    setState(() {
                      _auto_save_chats = value;
                    });
                  },
                ),
                _build_tile(
                  icon: Icons.delete_sweep,
                  title: 'Clear Chat History',
                  subtitle: 'Delete all saved chats',
                  onTap: () => _show_clear_history_dialog(),
                ),
              ],
            ),

            const SizedBox(height: AppDimens.spacingL),

            // Privacy Settings
            _build_section(
              title: 'Privacy & Security',
              children: [
                _build_switch_tile(
                  icon: Icons.analytics_outlined,
                  title: 'Send Analytics',
                  subtitle: 'Help improve the app',
                  value: _send_analytics,
                  onChanged: (value) {
                    setState(() {
                      _send_analytics = value;
                    });
                  },
                ),
                _build_tile(
                  icon: Icons.privacy_tip_outlined,
                  title: 'Privacy Policy',
                  onTap: () {
                    // Open privacy policy
                  },
                ),
                _build_tile(
                  icon: Icons.description_outlined,
                  title: 'Terms of Service',
                  onTap: () {
                    // Open terms of service
                  },
                ),
              ],
            ),

            const SizedBox(height: AppDimens.spacingL),

            // About Section
            _build_section(
              title: 'About',
              children: [
                _build_tile(
                  icon: Icons.info_outline,
                  title: 'App Version',
                  subtitle: '1.0.0',
                ),
                _build_tile(
                  icon: Icons.rate_review_outlined,
                  title: 'Rate App',
                  onTap: () {
                    // Open app store rating
                  },
                ),
                _build_tile(
                  icon: Icons.share_outlined,
                  title: 'Share App',
                  onTap: () {
                    // Share app
                  },
                ),
                _build_tile(
                  icon: Icons.bug_report_outlined,
                  title: 'Report a Bug',
                  onTap: () {
                    // Open bug report
                  },
                ),
              ],
            ),

            const SizedBox(height: AppDimens.spacingXL),

            // Danger Zone
            _build_section(
              title: 'Danger Zone',
              children: [
                _build_tile(
                  icon: Icons.delete_forever,
                  title: 'Delete Account',
                  subtitle: 'Permanently delete your account',
                  text_color: AppTheme.errorColor,
                  icon_color: AppTheme.errorColor,
                  onTap: () => _show_delete_account_dialog(),
                ),
              ],
            ),

            const SizedBox(height: AppDimens.spacingXL),
          ],
        ),
      ),
    );
  }

  Widget _build_section({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: AppDimens.paddingS),
          child: Text(
            title,
            style: AppTheme.labelLarge.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: AppDimens.spacingS),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.surfaceColor,
            borderRadius: BorderRadius.circular(AppDimens.radiusM),
            border: Border.all(color: AppTheme.borderColor),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _build_tile({
    required IconData icon,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
    Color? text_color,
    Color? icon_color,
  }) {
    return ListTile(
      leading: Icon(
        icon,
        color: icon_color ?? AppTheme.iconPrimary,
      ),
      title: Text(
        title,
        style: AppTheme.bodyMedium.copyWith(
          color: text_color ?? AppTheme.textPrimary,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: AppTheme.bodySmall.copyWith(
                color: AppTheme.textSecondary,
              ),
            )
          : null,
      trailing: onTap != null
          ? Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: AppTheme.iconSecondary,
            )
          : null,
      onTap: onTap,
    );
  }

  Widget _build_switch_tile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppTheme.iconPrimary),
      title: Text(title, style: AppTheme.bodyMedium),
      subtitle: Text(
        subtitle,
        style: AppTheme.bodySmall.copyWith(
          color: AppTheme.textSecondary,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: AppTheme.primaryColor,
      ),
    );
  }

  Widget _build_selection_tile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return _build_tile(
      icon: icon,
      title: title,
      subtitle: subtitle,
      onTap: onTap,
    );
  }

  void _show_language_dialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select Language'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _build_radio_option('English', _selected_language, (value) {
                setState(() => _selected_language = value);
                Navigator.pop(context);
              }),
              _build_radio_option('Arabic', _selected_language, (value) {
                setState(() => _selected_language = value);
                Navigator.pop(context);
              }),
              _build_radio_option('French', _selected_language, (value) {
                setState(() => _selected_language = value);
                Navigator.pop(context);
              }),
            ],
          ),
        );
      },
    );
  }

  void _show_model_dialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select AI Model'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _build_radio_option('GPT-4', _selected_model, (value) {
                setState(() => _selected_model = value);
                Navigator.pop(context);
              }),
              _build_radio_option('GPT-3.5', _selected_model, (value) {
                setState(() => _selected_model = value);
                Navigator.pop(context);
              }),
              _build_radio_option('Claude', _selected_model, (value) {
                setState(() => _selected_model = value);
                Navigator.pop(context);
              }),
            ],
          ),
        );
      },
    );
  }

  void _show_font_size_dialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Select Font Size'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: ['Small', 'Medium', 'Large']
                .map((size) => ListTile(
                      title: Text(size),
                      onTap: () => Navigator.pop(context),
                    ))
                .toList(),
          ),
        );
      },
    );
  }

  void _show_clear_history_dialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Clear Chat History'),
          content: const Text(
            'Are you sure you want to delete all chat history? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Chat history cleared')),
                );
              },
              child: Text(
                'Clear',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.errorColor,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _show_delete_account_dialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Account'),
          content: const Text(
            'Are you sure you want to permanently delete your account? All your data will be lost. This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                // Implement account deletion
              },
              child: Text(
                'Delete',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.errorColor,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _build_radio_option(
    String label,
    String group_value,
    ValueChanged<String> onChanged,
  ) {
    return RadioListTile<String>(
      title: Text(label),
      value: label,
      groupValue: group_value,
      onChanged: (value) => onChanged(value!),
      activeColor: AppTheme.primaryColor,
    );
  }
}