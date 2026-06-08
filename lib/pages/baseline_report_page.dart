import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../components/app_header.dart';
import '../components/buttons.dart';
import '../components/metric_card.dart';
import '../components/schulte_scaffold.dart';
import '../components/soft_card.dart';
import '../testing/app_test_keys.dart';
import '../theme/app_theme.dart';

class BaselineReportPage extends StatelessWidget {
  const BaselineReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final report = AppStateScope.of(context).baselineReport;
    if (report == null) {
      return SchulteScaffold(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppHeader(
              title: '基线报告',
              subtitle: '完成首次测评后生成',
              onBack: () => Navigator.pop(context),
            ),
            const SizedBox(height: 22),
            SoftCard(
              color: AppColors.primarySoft,
              child: Column(
                children: const [
                  Icon(
                    Icons.content_paste_search_rounded,
                    color: AppColors.primary,
                    size: 66,
                  ),
                  SizedBox(height: 12),
                  Text(
                    '还没有基线报告',
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '首次测评是可选路径，可以随时回来完成。',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.muted,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            PrimaryButton(
              key: AppTestKeys.baselineIntroStart,
              label: '开始测评',
              icon: Icons.play_arrow_rounded,
              onPressed: () => Navigator.pushReplacementNamed(
                context,
                '/baseline-test',
              ),
            ),
          ],
        ),
      );
    }

    return SchulteScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppHeader(
            title: '基线报告',
            subtitle: '这是后续训练进步的参考起点',
            onBack: () => Navigator.pop(context),
          ),
          const SizedBox(height: 22),
          SoftCard(
            color: AppColors.primarySoft,
            child: Column(
              children: [
                const Icon(
                  Icons.shield_rounded,
                  color: AppColors.primary,
                  size: 66,
                ),
                const SizedBox(height: 10),
                const Text(
                  '已生成个人起始基线',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '推荐起始训练：${report.recommendedLevel}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: MetricCard(
                  label: '搜索效率',
                  value: report.searchEfficiency,
                  caption: '个/秒',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MetricCard(
                  label: '准确率',
                  value: report.accuracy,
                  caption: '稳定起点',
                  color: AppColors.green,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: MetricCard(
                  label: '稳定度',
                  value: report.stability,
                  caption: '继续观察',
                  color: AppColors.purple,
                ),
              ),
            ],
          ),
          const Spacer(),
          PrimaryButton(
            key: AppTestKeys.baselineReportHome,
            label: '进入首页',
            icon: Icons.home_rounded,
            onPressed: () {
              Navigator.pushNamedAndRemoveUntil(
                context,
                '/main',
                (route) => false,
              );
            },
          ),
        ],
      ),
    );
  }
}
