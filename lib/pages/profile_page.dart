import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../components/app_header.dart';
import '../components/setting_list_item.dart';
import '../components/soft_card.dart';
import '../models/training_mode.dart';
import '../theme/app_theme.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final profile = state.profile;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppHeader(
            title: '我的',
            subtitle: '个性化设置与本地数据管理',
          ),
          const SizedBox(height: 16),
          SoftCard(
            child: Row(
              children: [
                Container(
                  width: 70,
                  height: 70,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Image.asset(profile.avatar),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            profile.nickname,
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${profile.age}岁',
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'ID: 20240520',
                        style: TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SoftCard(
            child: Column(
              children: [
                SettingListItem(
                  icon: Icons.flag_rounded,
                  title: '默认难度',
                  value: profile.defaultDifficulty,
                  onTap: () => _showDifficultySheet(context, state),
                ),
                SettingListItem(
                  icon: Icons.schedule_rounded,
                  title: '每日训练时长',
                  value: '${profile.dailyDuration} 分钟',
                  onTap: () => _showDurationSheet(context, state),
                ),
                SettingListItem(
                  icon: Icons.volume_up_rounded,
                  title: '声音效果',
                  trailing: Switch(
                    value: profile.soundEnabled,
                    onChanged: (value) =>
                        state.updateSettings(soundEnabled: value),
                  ),
                ),
                SettingListItem(
                  icon: Icons.notifications_active_rounded,
                  title: '震动反馈',
                  trailing: Switch(
                    value: profile.vibrationEnabled,
                    onChanged: (value) =>
                        state.updateSettings(vibrationEnabled: value),
                  ),
                ),
                SettingListItem(
                  icon: Icons.tips_and_updates_rounded,
                  title: '提示模式',
                  value: profile.trainingMode.label,
                  onTap: () => _showModeSheet(context, state),
                ),
                SettingListItem(
                  icon: Icons.storage_rounded,
                  title: '本地数据管理',
                  value: '${state.sessions.length} 条记录',
                  onTap: () => _showDataDialog(context, state),
                ),
                SettingListItem(
                  icon: Icons.analytics_rounded,
                  title: '指标说明',
                  onTap: () => _showMetricsDialog(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SoftCard(
            color: AppColors.primarySoft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Icon(Icons.star_rounded, color: AppColors.yellow, size: 30),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '保持每日 3-5 分钟训练，先保证准确率和稳定性，再循序渐进挑战更高难度。',
                    style: TextStyle(
                      color: AppColors.ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SoftCard(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            child: Column(
              children: [
                SettingListItem(
                  icon: Icons.info_rounded,
                  title: '关于与反馈',
                  onTap: () => _showAboutDialog(context),
                ),
                SettingListItem(
                  icon: Icons.feedback_rounded,
                  title: '意见反馈',
                  onTap: () => _showFeedbackDialog(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showDifficultySheet(BuildContext context, AppState state) {
    const options = ['4×4 初级', '5×5 中级', '6×6 进阶', 'A-Y 进阶'];
    _showOptionSheet(
      context: context,
      title: '默认难度',
      options: options,
      currentValue: state.profile.defaultDifficulty,
      onSelected: (value) => state.updateSettings(defaultDifficulty: value),
    );
  }

  void _showDurationSheet(BuildContext context, AppState state) {
    const options = ['5', '10', '15', '20', '30'];
    _showOptionSheet(
      context: context,
      title: '每日训练时长',
      options: options,
      currentValue: '${state.profile.dailyDuration}',
      suffix: ' 分钟',
      onSelected: (value) =>
          state.updateSettings(dailyDuration: int.parse(value)),
    );
  }

  void _showModeSheet(BuildContext context, AppState state) {
    _showOptionSheet(
      context: context,
      title: '提示模式',
      options: TrainingMode.values.map((mode) => mode.label).toList(),
      currentValue: state.profile.trainingMode.label,
      onSelected: (value) {
        final mode = TrainingMode.values.firstWhere(
          (mode) => mode.label == value,
          orElse: () => TrainingMode.standard,
        );
        state.updateSettings(trainingMode: mode);
      },
    );
  }

  void _showOptionSheet({
    required BuildContext context,
    required String title,
    required List<String> options,
    required String currentValue,
    required ValueChanged<String> onSelected,
    String suffix = '',
  }) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 12),
                for (final option in options)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      '$option$suffix',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    trailing: currentValue == option
                        ? const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.primary,
                          )
                        : null,
                    onTap: () {
                      onSelected(option);
                      Navigator.pop(sheetContext);
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showDataDialog(BuildContext context, AppState state) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('本地数据管理'),
          content: Text('当前保存 ${state.sessions.length} 条训练记录，可清空记录或重置本地状态。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () {
                state.clearTrainingSessions();
                Navigator.pop(dialogContext);
              },
              child: const Text('清空记录'),
            ),
            TextButton(
              onPressed: () {
                state.resetLocalState();
                Navigator.pop(dialogContext);
              },
              child: const Text('重置'),
            ),
          ],
        );
      },
    );
  }

  void _showAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: '儿童舒尔特方格',
      applicationVersion: '1.0.0',
      children: const [
        Text('本地离线使用，训练记录仅保存在当前设备。'),
      ],
    );
  }

  void _showMetricsDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('指标说明'),
          content: const Text(
            '平均用时表示每个目标的点击耗时；准确率按正确点击占总尝试计算；稳定度结合错误次数和准确率生成。',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('知道了'),
            ),
          ],
        );
      },
    );
  }

  void _showFeedbackDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('意见反馈'),
          content: TextField(
            controller: controller,
            minLines: 3,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText: '写下训练卡点、题型建议或页面体验',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('反馈已记录，感谢你的建议'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              child: const Text('提交'),
            ),
          ],
        );
      },
    ).then((_) => controller.dispose());
  }
}
