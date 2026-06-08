import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../components/app_header.dart';
import '../components/empty_state.dart';
import '../components/soft_card.dart';
import '../components/trend_chart_card.dart';
import '../models/training_session.dart';
import '../models/training_type.dart';
import '../theme/app_theme.dart';

class RecordPage extends StatefulWidget {
  const RecordPage({
    this.initialType = TrainingType.number,
    super.key,
  });

  final TrainingType initialType;

  @override
  State<RecordPage> createState() => _RecordPageState();
}

class _RecordPageState extends State<RecordPage> {
  late TrainingType _selectedType;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType;
  }

  @override
  Widget build(BuildContext context) {
    final sessions = AppStateScope.of(context)
        .sessions
        .where((session) => session.trainingType == _selectedType)
        .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppHeader(
            title: '训练记录',
            subtitle: '按类型查看最近训练和趋势',
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: TrainingType.values.map((type) {
                final selected = _selectedType == type;
                return Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: ChoiceChip(
                    selected: selected,
                    label: Text(type.title),
                    onSelected: (_) => setState(() => _selectedType = type),
                    selectedColor: AppColors.primary,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: selected ? Colors.white : AppColors.ink,
                      fontWeight: FontWeight.w900,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                      side: BorderSide(
                        color: selected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),
          if (sessions.isEmpty)
            EmptyState(
              title: '暂无训练记录',
              message: '快去完成第一次训练吧',
              buttonLabel: '开始第一次训练',
              onPressed: () => Navigator.pushNamed(
                context,
                '/training-prepare',
                arguments: _selectedType,
              ),
            )
          else
            _RecentSessions(
              sessions: sessions,
              onTap: (session) => Navigator.pushNamed(
                context,
                '/result',
                arguments: session,
              ),
            ),
          if (sessions.isNotEmpty) ...[
            const SizedBox(height: 16),
            TrendChartCard(
              title: '平均用时',
              value: '${_averageSeconds(sessions).toStringAsFixed(1)}秒',
              color: AppColors.primary,
            ),
            const SizedBox(height: 12),
            TrendChartCard(
              title: '准确率趋势',
              value: '${(_averageAccuracy(sessions) * 100).round()}%',
              color: AppColors.green,
            ),
            const SizedBox(height: 12),
            TrendChartCard(
              title: '训练次数',
              value: '${sessions.length}局',
              color: AppColors.orange,
            ),
          ],
        ],
      ),
    );
  }

  double _averageAccuracy(List<TrainingSession> sessions) {
    final sum = sessions
        .map((session) => session.accuracy)
        .fold<double>(0, (total, value) => total + value);
    return sum / sessions.length;
  }

  double _averageSeconds(List<TrainingSession> sessions) {
    final sum = sessions
        .map((session) => session.averageTimePerItem)
        .fold<double>(0, (total, value) => total + value);
    return sum / sessions.length;
  }
}

class _RecentSessions extends StatelessWidget {
  const _RecentSessions({
    required this.sessions,
    required this.onTap,
  });

  final List<TrainingSession> sessions;
  final ValueChanged<TrainingSession> onTap;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: const [
              Text(
                '最近训练',
                style: TextStyle(
                  color: AppColors.ink,
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Spacer(),
              Text(
                '查看全部',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final session in sessions)
            InkWell(
              onTap: () => onTap(session),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.pageTop,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.bar_chart_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${session.difficulty} · ${session.title}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '用时 ${_formatDuration(session.duration)} · 错 ${session.wrongCount} · 准 ${(session.accuracy * 100).round()}%',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 11.5,
                              height: 1.25,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: session.stabilityLevel.startsWith('A')
                            ? AppColors.greenSoft
                            : AppColors.orangeSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        session.stabilityLevel,
                        style: TextStyle(
                          color: session.stabilityLevel.startsWith('A')
                              ? AppColors.green
                              : AppColors.orange,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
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
