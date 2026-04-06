import 'package:flutter/material.dart';
import 'package:safesound/utils/app_colors.dart';

/// Reusable gradient header matching the SafeSound teal theme
class GradientHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final double height;
  final Widget? child;

  const GradientHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.height = 160,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: child ??
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(height: 8),
                  ],
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.textOnPrimary,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      style: TextStyle(
                        color: AppColors.textOnPrimary.withOpacity(0.85),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ],
              ),
        ),
      ),
    );
  }
}
