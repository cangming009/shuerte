import 'package:flutter/material.dart';

import '../components/app_header.dart';
import '../components/buttons.dart';
import '../components/schulte_scaffold.dart';
import '../components/soft_card.dart';
import '../testing/app_test_keys.dart';
import '../theme/app_theme.dart';

class BaselineIntroPage extends StatelessWidget {
  const BaselineIntroPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SchulteScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppHeader(
            title: '为什么需要基线？',
            subtitle: '先了解当前水平，后续进步才看得见',
            onBack: () => Navigator.pop(context),
          ),
          const SizedBox(height: 22),
          SoftCard(
            color: AppColors.primarySoft,
            child: Column(
              children: const [
                _BaselineReason(
                  icon: Icons.search_rounded,
                  title: '先了解当前水平',
                  body: '用一组轻量测评，找到孩子现在最舒服的起点。',
                ),
                _BaselineReason(
                  icon: Icons.trending_up_rounded,
                  title: '训练进步可量化',
                  body: '后续专注成长指数、准确率和稳定度都以个人基线为参考。',
                ),
                _BaselineReason(
                  icon: Icons.tune_rounded,
                  title: '推荐起始难度',
                  body: '系统会根据基线推荐规格，避免一开始太简单或太吃力。',
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SoftCard(
            child: Row(
              children: [
                Image.asset(AppAssets.book, width: 72, height: 72),
                const SizedBox(width: 14),
                const Expanded(
                  child: Text(
                    '测评将依次完成 3×3、4×4、5×5 三轮，过程中只显示当前目标，不提示目标位置。',
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          PrimaryButton(
            key: AppTestKeys.baselineIntroStart,
            label: '开始基线测评',
            icon: Icons.play_arrow_rounded,
            onPressed: () => Navigator.pushNamed(context, '/baseline-test'),
          ),
        ],
      ),
    );
  }
}

class _BaselineReason extends StatelessWidget {
  const _BaselineReason({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
