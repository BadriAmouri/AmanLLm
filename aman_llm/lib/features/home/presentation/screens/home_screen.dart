// lib/features/home/presentation/screens/home_screen.dart

import 'package:aman_llm/features/chat/presentation/screens/chat_screen.dart';
import 'package:aman_llm/features/chat/presentation/screens/history_screen.dart';
import 'package:aman_llm/features/profile/presentation/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/dimens.dart';
import '../../../../core/constants/route_constants.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _current_index = 0;

  final List<Widget> _screens = [
    const ChatScreen(),
    const HistoryScreen(),
    const ProfileScreen(),
  ];

  void _on_tab_tapped(int index) {
    setState(() {
      _current_index = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: _screens[_current_index],
      bottomNavigationBar: _build_bottom_nav_bar(),
    );
  }

  Widget _build_bottom_nav_bar() {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.paddingM,
            vertical: AppDimens.paddingS,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _build_nav_item(
                icon: Icons.chat_bubble_outline,
                label: 'Chat',
                index: 0,
              ),
              _build_nav_item(
                icon: Icons.access_time,
                label: 'History',
                index: 1,
              ),
              _build_nav_item(
                icon: Icons.person_outline,
                label: 'Profile',
                index: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _build_nav_item({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final is_active = _current_index == index;

    return InkWell(
      onTap: () => _on_tab_tapped(index),
      borderRadius: BorderRadius.circular(AppDimens.radiusM),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimens.paddingM,
          vertical: AppDimens.paddingS,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: is_active ? AppTheme.primaryColor : AppTheme.iconSecondary,
              size: AppDimens.iconSizeM,
            ),
            const SizedBox(height: 4),
            if (is_active)
              Container(
                width: 4,
                height: 4,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.primaryColor,
                ),
              ),
          ],
        ),
      ),
    );
  }
}