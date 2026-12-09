import 'package:flutter/material.dart';
import '../constants/app_constants.dart';
import '../theme/app_colors.dart';
import 'motion_widgets.dart';

/// Reusable modern card component for Powerdrive screens.
/// Features a crisp white background, subtle refined border, rounded corners, and smooth tactile press feedback.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppConstants.spacingBase),
    this.margin,
    this.onTap,
    this.borderColor,
    this.backgroundColor = AppColors.surface,
    this.borderRadius = AppConstants.radiusLg,
    this.gradient,
    this.elevation = 0,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final Color? borderColor;
  final Color backgroundColor;
  final double borderRadius;
  final Gradient? gradient;
  final double elevation;

  @override
  Widget build(BuildContext context) {
    final Widget cardContent = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Material(
        color: Colors.transparent,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(borderRadius),
                child: Padding(padding: padding, child: child),
              )
            : Padding(padding: padding, child: child),
      ),
    );

    final Widget card = Container(
      margin: margin,
      decoration: BoxDecoration(
        color: gradient == null ? backgroundColor : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: borderColor ?? AppColors.border,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color.fromRGBO(15, 23, 42, 0.045),
            blurRadius: elevation > 0 ? 16 : 8,
            offset: Offset(0, elevation > 0 ? 5 : 2),
          ),
        ],
      ),
      child: cardContent,
    );

    if (onTap != null) {
      return TactileScaleTap(onTap: onTap, child: card);
    }

    return card;
  }
}
