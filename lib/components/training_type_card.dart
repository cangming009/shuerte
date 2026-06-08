import 'package:flutter/material.dart';

import '../models/training_type.dart';
import '../testing/app_test_keys.dart';
import '../theme/app_theme.dart';
import 'soft_card.dart';

class TrainingTypeCard extends StatelessWidget {
  const TrainingTypeCard({
    required this.trainingType,
    required this.onTap,
    this.compact = false,
    super.key,
  });

  final TrainingType trainingType;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final accent = _accentFor(trainingType);
    final soft = _softFor(trainingType);

    final testKey = AppTestKeys.trainingType(trainingType.name);

    return Semantics(
      identifier: AppTestKeys.semanticId(testKey),
      label: trainingType.title,
      button: true,
      child: SoftCard(
        onTap: onTap,
        color: soft,
        borderColor: AppColors.alpha(accent, 0.2),
        padding: EdgeInsets.all(compact ? 12 : 18),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    trainingType.title,
                    style: TextStyle(
                      color: accent,
                      fontSize: compact ? 15 : 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    trainingType.subtitle,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (!compact) ...[
                    const SizedBox(height: 14),
                    Text(
                      trainingType.supportText,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            _TrainingIcon(type: trainingType, accent: accent),
          ],
        ),
      ),
    );
  }

  Color _accentFor(TrainingType type) {
    return switch (type) {
      TrainingType.number => AppColors.primary,
      TrainingType.letter => AppColors.green,
      TrainingType.poem => AppColors.orange,
    };
  }

  Color _softFor(TrainingType type) {
    return switch (type) {
      TrainingType.number => AppColors.primarySoft,
      TrainingType.letter => AppColors.greenSoft,
      TrainingType.poem => AppColors.orangeSoft,
    };
  }
}

class _TrainingIcon extends StatelessWidget {
  const _TrainingIcon({
    required this.type,
    required this.accent,
  });

  final TrainingType type;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    if (type == TrainingType.poem) {
      return SizedBox(
        width: 76,
        height: 76,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(Icons.history_edu_rounded, size: 58, color: accent),
            Positioned(
              right: 3,
              bottom: 4,
              child: Icon(Icons.search_rounded, color: accent, size: 26),
            ),
          ],
        ),
      );
    }

    final labels = type == TrainingType.number
        ? ['1', '2', '3', '4', '5', '6', '7', '8', '9']
        : ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H', 'I'];

    return SizedBox(
      width: 78,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: labels.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 4,
          crossAxisSpacing: 4,
        ),
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(7),
              border: Border.all(color: AppColors.alpha(accent, 0.32)),
            ),
            child: Center(
              child: Text(
                labels[index],
                style: TextStyle(
                  color: accent,
                  fontWeight: FontWeight.w900,
                  fontSize: 12,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
