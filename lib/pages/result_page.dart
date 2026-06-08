import 'package:flutter/material.dart';

import '../components/app_header.dart';
import '../components/buttons.dart';
import '../components/schulte_scaffold.dart';
import '../components/soft_card.dart';
import '../models/training_session.dart';
import '../models/training_type.dart';
import '../testing/app_test_keys.dart';
import '../theme/app_theme.dart';

class ResultPage extends StatelessWidget {
  const ResultPage({
    required this.session,
    super.key,
  });

  final TrainingSession session;

  @override
  Widget build(BuildContext context) {
    final accuracyPercent = (session.accuracy * 100).round();
    final encouragement =
        session.stabilityLevel.startsWith('A') ? '太棒了，继续保持！' : '已经完成训练，稳一点会更好！';

    return SchulteScaffold(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppHeader(
              title: '训练结果',
              subtitle: session.trainingType.title,
              onBack: () => Navigator.pushNamedAndRemoveUntil(
                context,
                '/main',
                (route) => false,
              ),
            ),
            const SizedBox(height: 18),
            SoftCard(
              color: AppColors.primarySoft,
              child: Column(
                children: [
                  const Icon(
                    Icons.workspace_premium_rounded,
                    color: AppColors.orange,
                    size: 70,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    session.stabilityLevel,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 48,
                      height: 1,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    encouragement,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  if (session.trainingType == TrainingType.number) ...[
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        accuracyPercent >= 95
                            ? '较个人基线：搜索效率提升 · 错误减少'
                            : '先稳住准确率，下一局会更顺',
                        style: const TextStyle(
                          color: AppColors.green,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            SoftCard(
              child: Column(
                children: [
                  _ResultMetricRow(
                    label: '用时',
                    value: _formatDuration(session.duration),
                  ),
                  _ResultMetricRow(
                    label: _averageLabel,
                    value: '${session.averageTimePerItem.toStringAsFixed(2)} 秒',
                  ),
                  _ResultMetricRow(label: '准确率', value: '$accuracyPercent%'),
                  _ResultMetricRow(
                    label: '稳定度',
                    value: session.stabilityLevel,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SoftCard(
              color: AppColors.pageTop,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lightbulb_rounded, color: AppColors.yellow),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '本局完成 ${session.correctCount}/${session.totalItems} 项，错误 ${session.wrongCount} 次。记录已保存到本地训练记录。',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            PrimaryButton(
              key: AppTestKeys.resultRetry,
              label: '再来一次',
              icon: Icons.refresh_rounded,
              onPressed: () => Navigator.pushReplacementNamed(
                context,
                '/training-prepare',
                arguments: session.trainingType,
              ),
            ),
            const SizedBox(height: 10),
            SecondaryButton(
              key: AppTestKeys.resultRecords,
              label: '查看记录',
              icon: Icons.bar_chart_rounded,
              onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context,
                '/main',
                (route) => false,
                arguments: session.trainingType,
              ),
            ),
            const SizedBox(height: 10),
            SecondaryButton(
              key: AppTestKeys.resultHome,
              label: '返回首页',
              icon: Icons.home_rounded,
              onPressed: () => Navigator.pushNamedAndRemoveUntil(
                context,
                '/main',
                (route) => false,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String get _averageLabel {
    return switch (session.trainingType) {
      TrainingType.number => '平均每数字用时',
      TrainingType.letter => '平均每字母用时',
      TrainingType.poem => '平均每句用时',
    };
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

class _ResultMetricRow extends StatelessWidget {
  const _ResultMetricRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
