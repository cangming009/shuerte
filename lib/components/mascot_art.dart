import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ChildMascot extends StatelessWidget {
  const ChildMascot({
    this.size = 120,
    this.compact = false,
    super.key,
  });

  final double size;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          _MascotFallback(size: size, compact: compact),
          Image.asset(
            AppAssets.astronaut,
            width: size,
            height: size,
            fit: BoxFit.contain,
            frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
              if (frame == null && !wasSynchronouslyLoaded) {
                return const SizedBox.shrink();
              }
              return child;
            },
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _MascotFallback extends StatelessWidget {
  const _MascotFallback({
    required this.size,
    required this.compact,
  });

  final double size;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final moonSize = size * (compact ? 0.78 : 0.7);
    final headSize = size * (compact ? 0.58 : 0.48);
    final faceSize = headSize * 0.72;

    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          bottom: size * 0.08,
          child: Container(
            width: moonSize,
            height: moonSize * 0.72,
            decoration: BoxDecoration(
              color: AppColors.alpha(AppColors.purple, 0.22),
              borderRadius: BorderRadius.circular(moonSize),
              border: Border.all(
                color: AppColors.alpha(AppColors.primary, 0.16),
              ),
            ),
          ),
        ),
        Positioned(
          top: size * (compact ? 0.17 : 0.1),
          child: Container(
            width: headSize,
            height: headSize,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.alpha(AppColors.primary, 0.72),
                width: size < 70 ? 2 : 4,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.alpha(AppColors.primary, 0.16),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Center(
              child: Container(
                width: faceSize,
                height: faceSize,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFD6B2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.face_retouching_natural_rounded,
                  color: const Color(0xFF7B4932),
                  size: faceSize * 0.68,
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: size * (compact ? 0.12 : 0.16),
          top: size * (compact ? 0.15 : 0.08),
          child: Icon(
            Icons.star_rounded,
            color: AppColors.yellow,
            size: size * (compact ? 0.18 : 0.16),
          ),
        ),
      ],
    );
  }
}
