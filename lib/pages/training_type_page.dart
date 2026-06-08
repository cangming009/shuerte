import 'package:flutter/material.dart';

import '../components/app_header.dart';
import '../components/schulte_scaffold.dart';
import '../components/training_type_card.dart';
import '../models/training_type.dart';

class TrainingTypePage extends StatelessWidget {
  const TrainingTypePage({super.key});

  @override
  Widget build(BuildContext context) {
    return SchulteScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppHeader(
            title: '选择训练类型',
            subtitle: '请选择要训练的分类',
            onBack: () => Navigator.pop(context),
          ),
          const SizedBox(height: 22),
          for (final type in TrainingType.values) ...[
            TrainingTypeCard(
              trainingType: type,
              onTap: () => Navigator.pushNamed(
                context,
                '/training-prepare',
                arguments: type,
              ),
            ),
            const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }
}
