// lib/features/onboarding/presentation/widgets/onboarding_widgets.dart

import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/dimens.dart';

/// Page indicator dots for onboarding
class OnboardingPageIndicator extends StatelessWidget {
  final int page_count;
  final int current_page;
  final Color active_color;
  final Color inactive_color;

  const OnboardingPageIndicator({
    super.key,
    required this.page_count,
    required this.current_page,
    this.active_color = AppTheme.primaryColor,
    this.inactive_color = AppTheme.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        page_count,
        (index) => AnimatedContainer(
          duration: AppDimens.animationFast,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: current_page == index ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: current_page == index ? active_color : inactive_color,
          ),
        ),
      ),
    );
  }
}

/// Navigation control buttons for onboarding
class OnboardingNavigationButtons extends StatelessWidget {
  final bool can_go_back;
  final VoidCallback on_previous;
  final VoidCallback on_next;

  const OnboardingNavigationButtons({
    super.key,
    required this.can_go_back,
    required this.on_previous,
    required this.on_next,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimens.paddingS),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusCircular),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Previous button
          IconButton(
            onPressed: can_go_back ? on_previous : null,
            icon: Icon(
              Icons.arrow_back,
              color: can_go_back
                  ? AppTheme.iconPrimary
                  : AppTheme.textDisabled,
            ),
          ),
          Container(
            width: 1,
            height: 24,
            color: AppTheme.dividerColor,
          ),
          // Next button
          IconButton(
            onPressed: on_next,
            icon: const Icon(
              Icons.arrow_forward,
              color: AppTheme.primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Aman logo widget
class AmanLogo extends StatelessWidget {
  final double size;

  const AmanLogo({
    super.key,
    this.size = AppDimens.logoSizeL,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _AmanLogoPainter(),
      ),
    );
  }
}

class _AmanLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.primaryColor
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.18;
    final distance = size.width * 0.25;

    // Top shape
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(center.dx, center.dy - distance),
          width: radius * 2,
          height: radius * 2,
        ),
        const Radius.circular(12),
      ),
      paint,
    );

    // Bottom left shape
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            center.dx - distance * 0.866,
            center.dy + distance * 0.5,
          ),
          width: radius * 2,
          height: radius * 2,
        ),
        const Radius.circular(12),
      ),
      paint,
    );

    // Bottom right shape
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(
            center.dx + distance * 0.866,
            center.dy + distance * 0.5,
          ),
          width: radius * 2,
          height: radius * 2,
        ),
        const Radius.circular(12),
      ),
      paint,
    );

    // Center white triangle
    final whitePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(center.dx, center.dy - radius * 0.6);
    path.lineTo(center.dx - radius * 0.5, center.dy + radius * 0.3);
    path.lineTo(center.dx + radius * 0.5, center.dy + radius * 0.3);
    path.close();

    canvas.drawPath(path, whitePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Skip button for onboarding
class OnboardingSkipButton extends StatelessWidget {
  final VoidCallback on_pressed;

  const OnboardingSkipButton({
    super.key,
    required this.on_pressed,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: on_pressed,
      child: Text(
        'Skip',
        style: AppTheme.bodyMedium.copyWith(
          color: AppTheme.textTertiary,
        ),
      ),
    );
  }
}

/// Onboarding page content widget
class OnboardingPageContent extends StatelessWidget {
  final String title;
  final String description;
  final Widget? image_widget;

  const OnboardingPageContent({
    super.key,
    required this.title,
    required this.description,
    this.image_widget,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingL),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Image
          if (image_widget != null) ...[
            Container(
              height: AppDimens.onboardingImageHeight,
              decoration: BoxDecoration(
                color: AppTheme.cardBackground,
                borderRadius: BorderRadius.circular(AppDimens.radiusXL),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppDimens.radiusXL),
                child: image_widget,
              ),
            ),
            const SizedBox(height: AppDimens.spacingXXL),
          ],

          // Title
          Text(
            title,
            style: AppTheme.heading2.copyWith(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.w700,
              fontSize: 30,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppDimens.spacingM),

          // Description
          Text(
            description,
            style: AppTheme.bodyMedium.copyWith(
              color: AppTheme.textSecondary,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Primary action button used in onboarding/welcome screens
class PrimaryActionButton extends StatelessWidget {
  final String text;
  final VoidCallback on_pressed;
  final bool is_loading;

  const PrimaryActionButton({
    super.key,
    required this.text,
    required this.on_pressed,
    this.is_loading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AppDimens.buttonHeightL,
      child: ElevatedButton(
        onPressed: is_loading ? null : on_pressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
          elevation: AppDimens.elevationS,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusM),
          ),
          disabledBackgroundColor: AppTheme.primaryColor.withOpacity(0.6),
        ),
        child: is_loading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                text,
                style: AppTheme.buttonLarge,
              ),
      ),
    );
  }
}