import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class SchulteScaffold extends StatelessWidget {
  const SchulteScaffold({
    required this.child,
    this.bottomNavigationBar,
    this.padding = const EdgeInsets.fromLTRB(18, 10, 18, 18),
    this.safeArea = true,
    super.key,
  });

  final Widget child;
  final Widget? bottomNavigationBar;
  final EdgeInsets padding;
  final bool safeArea;

  @override
  Widget build(BuildContext context) {
    final body = Stack(
      children: [
        const _SoftSpaceBackground(),
        Padding(
          padding: padding,
          child: safeArea ? SafeArea(child: child) : child,
        ),
      ],
    );

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: AppColors.pageBottom,
      bottomNavigationBar: bottomNavigationBar,
      body: body,
    );
  }
}

class _SoftSpaceBackground extends StatelessWidget {
  const _SoftSpaceBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.pageTop, AppColors.pageBottom],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -58,
            top: -44,
            width: 188,
            height: 188,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.alpha(AppColors.purple, 0.13),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: -40,
            bottom: 72,
            width: 128,
            height: 128,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.alpha(AppColors.primary, 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: 22,
            bottom: 22,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: AppColors.alpha(AppColors.yellow, 0.72),
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}
