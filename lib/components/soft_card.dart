import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class SoftCard extends StatelessWidget {
  const SoftCard({
    required this.child,
    this.color = AppColors.card,
    this.borderColor = AppColors.border,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.radius = 24,
    super.key,
  });

  final Widget child;
  final Color color;
  final Color borderColor;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: padding,
      decoration: softCardDecoration(
        color: color,
        borderColor: borderColor,
        radius: radius,
      ),
      child: child,
    );

    if (onTap == null) {
      return content;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(radius),
      child: content,
    );
  }
}
