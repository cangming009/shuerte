import 'dart:math';

import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../components/buttons.dart';
import '../components/growth_index_card.dart';
import '../components/mascot_art.dart';
import '../components/metric_card.dart';
import '../components/soft_card.dart';
import '../models/baseline_report.dart';
import '../models/training_session.dart';
import '../models/training_type.dart';
import '../testing/app_test_keys.dart';
import '../theme/app_theme.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    required this.onOpenRecords,
    super.key,
  });

  final VoidCallback onOpenRecords;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final profile = state.profile;
    final sessions = state.sessions;
    final isNewUser = !state.hasAnyTrainingData && !state.hasBaselineReport;
    void startDailyTraining() {
      Navigator.pushNamed(
        context,
        '/training-prepare',
        arguments: TrainingType.number,
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HomeHeader(
            nickname: profile.nickname,
            age: profile.age,
            onOpenRecords: onOpenRecords,
          ),
          const SizedBox(height: 16),
          if (isNewUser)
            _NewUserPanel(onStart: startDailyTraining)
          else if (state.hasEnoughGrowthData)
            _GrowthSection(
              state: state,
              sessions: sessions,
            )
          else
            _EarlyDataPanel(sessions: sessions),
          if (!isNewUser) ...[
            const SizedBox(height: 14),
            _TodayTrainingCard(
              completed: _hasTodaySession(sessions),
              lastSession: sessions.isEmpty ? null : sessions.first,
              onStart: startDailyTraining,
              onOpenRecords: onOpenRecords,
            ),
          ],
          const SizedBox(height: 12),
          _BaselineEntry(
            state: state,
            onStart: () => Navigator.pushNamed(context, '/baseline-intro'),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              const Text(
                '训练类型',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              Semantics(
                identifier: AppTestKeys.semanticId(AppTestKeys.homeTrainingTypes),
                label: '选择全部',
                button: true,
                child: TextButton(
                  key: AppTestKeys.homeTrainingTypes,
                  onPressed: () =>
                      Navigator.pushNamed(context, '/training-types'),
                  child: const Text(
                    '选择全部',
                    style: TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _ModuleGrid(
            onSelected: (type) => Navigator.pushNamed(
              context,
              '/training-prepare',
              arguments: type,
            ),
          ),
          const SizedBox(height: 14),
          const _LocalOnlyPill(),
        ],
      ),
    );
  }

  bool _hasTodaySession(List<TrainingSession> sessions) {
    final now = DateTime.now();
    return sessions.any((session) {
      final createdAt = session.createdAt;
      return createdAt.year == now.year &&
          createdAt.month == now.month &&
          createdAt.day == now.day;
    });
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.nickname,
    required this.age,
    required this.onOpenRecords,
  });

  final String nickname;
  final int age;
  final VoidCallback onOpenRecords;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
          ),
          child: const ChildMascot(size: 52, compact: true),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    nickname,
                    style: const TextStyle(
                      color: AppColors.ink,
                      fontSize: 18,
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
                      '$age岁',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              const Text(
                '今天也从一小局开始吧',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onOpenRecords,
          icon: const Icon(Icons.bar_chart_rounded),
          color: AppColors.ink,
          tooltip: '训练记录',
        ),
      ],
    );
  }
}

class _NewUserPanel extends StatelessWidget {
  const _NewUserPanel({
    required this.onStart,
  });

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      color: AppColors.primarySoft,
      padding: const EdgeInsets.fromLTRB(18, 18, 12, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '儿童舒尔特方格',
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      '今日训练',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      '数字方格 5×5 · 2局 · 约3分钟',
                      style: TextStyle(
                        color: AppColors.muted,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const ChildMascot(size: 98),
            ],
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            key: AppTestKeys.homeStartDaily,
            label: '开始今日训练',
            icon: Icons.arrow_forward_rounded,
            onPressed: onStart,
          ),
        ],
      ),
    );
  }
}

class _GrowthSection extends StatelessWidget {
  const _GrowthSection({
    required this.state,
    required this.sessions,
  });

  final AppState state;
  final List<TrainingSession> sessions;

  @override
  Widget build(BuildContext context) {
    final report = state.baselineReport;
    final score = sessions.isEmpty && report != null
        ? _baselineScore(report)
        : _growthScore(sessions);
    final delta =
        state.hasBaselineReport ? '基线已生成' : '近${min(sessions.length, 6)}局观察';
    final hasSessions = sessions.isNotEmpty;

    return Column(
      children: [
        GrowthIndexCard(
          score: score,
          deltaLabel: delta,
          points: _trendPoints(sessions),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: MetricCard(
                label: hasSessions ? '平均用时' : '搜索效率',
                value: hasSessions
                    ? '${_averageSeconds(sessions).toStringAsFixed(1)}秒'
                    : report?.searchEfficiency ?? '观察中',
                caption: hasSessions ? '每项目' : '个/秒',
                color: AppColors.green,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MetricCard(
                label: '准确率',
                value: hasSessions
                    ? '${(_averageAccuracy(sessions) * 100).round()}%'
                    : report?.accuracy ?? '观察中',
                caption: hasSessions ? '近${min(sessions.length, 6)}局' : '基线',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MetricCard(
                label: '稳定度',
                value: hasSessions
                    ? sessions.first.stabilityLevel
                    : report?.stability ?? '观察中',
                caption:
                    hasSessions ? '最近一局' : report?.recommendedLevel ?? '建议',
                color: AppColors.purple,
              ),
            ),
          ],
        ),
      ],
    );
  }

  int _growthScore(List<TrainingSession> sessions) {
    if (sessions.isEmpty) {
      return 76;
    }
    final accuracy = _averageAccuracy(sessions);
    final seconds = _averageSeconds(sessions);
    final wrongPenalty = sessions
        .take(6)
        .map((session) => session.wrongCount)
        .fold<int>(0, (sum, value) => sum + value);
    final speedScore = (24 - min(seconds, 8) * 2.2).clamp(6, 24);
    return (48 + accuracy * 28 + speedScore - wrongPenalty)
        .round()
        .clamp(55, 99)
        .toInt();
  }

  int _baselineScore(BaselineReport _) {
    return 76;
  }

  double _averageAccuracy(List<TrainingSession> sessions) {
    final recent = sessions.take(6).toList();
    if (recent.isEmpty) {
      return 1;
    }
    final sum = recent
        .map((session) => session.accuracy)
        .fold<double>(0, (total, value) => total + value);
    return sum / recent.length;
  }

  double _averageSeconds(List<TrainingSession> sessions) {
    final recent = sessions.take(6).toList();
    if (recent.isEmpty) {
      return 0;
    }
    final sum = recent
        .map((session) => session.averageTimePerItem)
        .fold<double>(0, (total, value) => total + value);
    return sum / recent.length;
  }

  List<double> _trendPoints(List<TrainingSession> sessions) {
    final recent = sessions.take(6).toList().reversed.toList();
    if (recent.length < 2) {
      return const [0.64, 0.48, 0.54, 0.44, 0.58, 0.32];
    }
    return recent.map((session) {
      final accuracy = session.accuracy;
      final wrongCount = session.wrongCount;
      return (0.88 - accuracy * 0.62 + wrongCount * 0.035)
          .clamp(0.1, 0.86)
          .toDouble();
    }).toList();
  }
}

class _EarlyDataPanel extends StatelessWidget {
  const _EarlyDataPanel({
    required this.sessions,
  });

  final List<TrainingSession> sessions;

  @override
  Widget build(BuildContext context) {
    final latest = sessions.first;
    return SoftCard(
      color: AppColors.pageTop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '训练概览',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _OverviewBadge(
                label: '最近',
                value: latest.trainingType.title,
                color: AppColors.primary,
              ),
              const SizedBox(width: 10),
              _OverviewBadge(
                label: '用时',
                value: _formatDuration(latest.duration),
                color: AppColors.green,
              ),
              const SizedBox(width: 10),
              _OverviewBadge(
                label: '准确率',
                value: '${(latest.accuracy * 100).round()}%',
                color: AppColors.orange,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            '继续完成几局后，首页会显示更完整的成长趋势。',
            style: TextStyle(
              color: AppColors.muted,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

class _OverviewBadge extends StatelessWidget {
  const _OverviewBadge({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.alpha(color, 0.09),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.alpha(color, 0.18)),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: AppColors.muted,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodayTrainingCard extends StatelessWidget {
  const _TodayTrainingCard({
    required this.completed,
    required this.onStart,
    required this.onOpenRecords,
    this.lastSession,
  });

  final bool completed;
  final TrainingSession? lastSession;
  final VoidCallback onStart;
  final VoidCallback onOpenRecords;

  @override
  Widget build(BuildContext context) {
    final session = lastSession;
    return SoftCard(
      color: completed ? AppColors.greenSoft : AppColors.primarySoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                completed
                    ? Icons.check_circle_rounded
                    : Icons.rocket_launch_rounded,
                color: completed ? AppColors.green : AppColors.primary,
              ),
              const SizedBox(width: 8),
              Text(
                completed ? '今日训练已完成' : '今日建议训练',
                style: const TextStyle(
                  color: AppColors.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            completed && session != null
                ? '${session.trainingType.title} · ${_formatDuration(session.duration)} · 准确率 ${(session.accuracy * 100).round()}%'
                : '数字方格 5×5 · 2局 · 约3分钟',
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          PrimaryButton(
            key: AppTestKeys.homeStartDaily,
            label: completed ? '再练一局' : '开始今日训练',
            icon:
                completed ? Icons.refresh_rounded : Icons.arrow_forward_rounded,
            onPressed: onStart,
          ),
          if (completed) ...[
            const SizedBox(height: 10),
            SecondaryButton(
              key: AppTestKeys.resultRecords,
              label: '查看记录',
              icon: Icons.bar_chart_rounded,
              onPressed: onOpenRecords,
            ),
          ],
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}

class _BaselineEntry extends StatelessWidget {
  const _BaselineEntry({
    required this.state,
    required this.onStart,
  });

  final AppState state;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final report = state.baselineReport;
    return SoftCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              report == null
                  ? Icons.fact_check_rounded
                  : Icons.verified_rounded,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  report == null ? '首次测评（可选）' : '基线已生成',
                  style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  report == null
                      ? '了解当前水平，也可以先跳过。'
                      : '推荐起始训练：${report.recommendedLevel}',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Semantics(
            identifier: AppTestKeys.semanticId(AppTestKeys.homeAssessmentEntry),
            label: report == null ? '去测评' : '查看基线报告',
            button: true,
            child: IconButton(
              key: AppTestKeys.homeAssessmentEntry,
              onPressed: report == null
                  ? onStart
                  : () => Navigator.pushNamed(context, '/baseline-report'),
              icon: const Icon(Icons.chevron_right_rounded),
              color: AppColors.primary,
              tooltip: report == null ? '去测评' : '查看基线报告',
            ),
          ),
        ],
      ),
    );
  }
}

class _ModuleGrid extends StatelessWidget {
  const _ModuleGrid({
    required this.onSelected,
  });

  final ValueChanged<TrainingType> onSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _HomeTrainingCard(
                trainingType: TrainingType.number,
                onTap: () => onSelected(TrainingType.number),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _HomeTrainingCard(
                trainingType: TrainingType.letter,
                onTap: () => onSelected(TrainingType.letter),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _HomeTrainingCard(
          trainingType: TrainingType.poem,
          wide: true,
          onTap: () => onSelected(TrainingType.poem),
        ),
      ],
    );
  }
}

class _LocalOnlyPill extends StatelessWidget {
  const _LocalOnlyPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shield_rounded, color: AppColors.primary, size: 18),
          SizedBox(width: 8),
          Flexible(
            child: Text(
              '所有训练数据仅保存在本地设备',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.ink,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeTrainingCard extends StatelessWidget {
  const _HomeTrainingCard({
    required this.trainingType,
    required this.onTap,
    this.wide = false,
  });

  final TrainingType trainingType;
  final VoidCallback onTap;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final accent = switch (trainingType) {
      TrainingType.number => AppColors.primary,
      TrainingType.letter => AppColors.green,
      TrainingType.poem => AppColors.orange,
    };
    final soft = switch (trainingType) {
      TrainingType.number => AppColors.primarySoft,
      TrainingType.letter => AppColors.greenSoft,
      TrainingType.poem => AppColors.orangeSoft,
    };
    final icon = switch (trainingType) {
      TrainingType.number => Icons.grid_on_rounded,
      TrainingType.letter => Icons.abc_rounded,
      TrainingType.poem => Icons.history_edu_rounded,
    };
    final testKey = switch (trainingType) {
      TrainingType.number => AppTestKeys.homeTrainingNumber,
      TrainingType.letter => AppTestKeys.homeTrainingLetter,
      TrainingType.poem => AppTestKeys.homeTrainingPoem,
    };

    return Semantics(
      identifier: AppTestKeys.semanticId(testKey),
      label: trainingType.title,
      button: true,
      child: InkWell(
        key: testKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          height: wide ? 108 : 150,
          padding: const EdgeInsets.all(12),
          decoration: softCardDecoration(
            color: soft,
            borderColor: AppColors.alpha(accent, 0.18),
            radius: 22,
          ),
          child: wide
              ? Row(
                  children: [
                    Icon(icon, color: accent, size: 34),
                    const SizedBox(width: 12),
                    Expanded(child: _TrainingCardText(trainingType, accent)),
                    const Icon(Icons.chevron_right_rounded,
                        color: AppColors.muted),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, color: accent, size: 28),
                    const Spacer(),
                    _TrainingCardText(trainingType, accent),
                  ],
                )
        ),
      ),
    );
  }
}

class _TrainingCardText extends StatelessWidget {
  const _TrainingCardText(this.trainingType, this.accent);

  final TrainingType trainingType;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          trainingType.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: accent,
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          trainingType.subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
