import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';

// ─────────────────────────────────────────────
//  KidsBackground – simple solid-colour wrapper.
//  Decorative background shapes removed to keep
//  the UI clean. shapeColor kept in signature for
//  backward-compatibility but is unused.
// ─────────────────────────────────────────────
class KidsBackground extends StatelessWidget {
  final Color bgColor;
  // ignore: unused_field
  final Color shapeColor;
  final Widget child;

  const KidsBackground({
    super.key,
    required this.bgColor,
    required this.shapeColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: bgColor,
      child: child,
    );
  }
}

// ─────────────────────────────────────────────
//  StarDisplay – row of 0-3 stars
// ─────────────────────────────────────────────
class StarDisplay extends StatelessWidget {
  final int stars;
  final double size;

  const StarDisplay(
      {super.key, required this.stars, this.size = AppSizes.starSm});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        3,
        (i) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Icon(
            i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
            color: i < stars ? AppColors.accentStar : AppColors.traceGuide,
            size: size,
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  KidsCard – solid white card with thick border
// ─────────────────────────────────────────────
class KidsCard extends StatelessWidget {
  final Widget child;
  final Color borderColor;
  final Color bgColor;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  const KidsCard({
    super.key,
    required this.child,
    this.borderColor = AppColors.btnSecondary,
    this.bgColor = AppColors.cardWhite,
    this.padding = const EdgeInsets.all(AppSizes.md),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(color: borderColor, width: AppSizes.cardBorderWidth),
          boxShadow: [
            BoxShadow(
              color: borderColor,
              offset: const Offset(0, AppSizes.cardElevationOffset),
              blurRadius: 0,
            ),
          ],
        ),
        padding: padding,
        child: child,
      ),
    );
  }
}
