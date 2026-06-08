import 'dart:math';

import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../components/app_header.dart';
import '../components/schulte_scaffold.dart';
import '../components/soft_card.dart';
import '../models/baseline_report.dart';
import '../theme/app_theme.dart';

class BaselineTestPage extends StatefulWidget {
  const BaselineTestPage({super.key});

  @override
  State<BaselineTestPage> createState() => _BaselineTestPageState();
}

class _BaselineTestPageState extends State<BaselineTestPage> {
  final List<int> _rounds = const [3, 4, 5];
  late final List<List<String>> _roundItems;
  late final DateTime _startedAt;
  int _roundIndex = 0;
  int _targetIndex = 0;
  int _wrongCount = 0;
  String? _wrongValue;

  @override
  void initState() {
    super.initState();
    _startedAt = DateTime.now();
    _roundItems = _rounds.map((size) {
      final values = List.generate(size * size, (index) => '${index + 1}');
      return values..shuffle(Random());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final size = _rounds[_roundIndex];
    final total = size * size;
    final target = '${_targetIndex + 1}';
    final completed =
        List.generate(_targetIndex, (index) => '${index + 1}').toSet();

    return SchulteScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppHeader(
            title: '基线测评',
            subtitle:
                '第 ${_roundIndex + 1} / ${_rounds.length} 局 · $size×$size',
            onBack: () => Navigator.pop(context),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SoftCard(
                    color: AppColors.pageTop,
                    child: Column(
                      children: [
                        Text(
                          '找到：$target',
                          style: const TextStyle(
                            color: AppColors.ink,
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _BaselineGrid(
                          values: _roundItems[_roundIndex],
                          completedValues: completed,
                          wrongValue: _wrongValue,
                          crossAxisCount: size,
                          onTap: _handleTap,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SoftCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            _BaselineStatus(
                              label: '当前规格',
                              value: '$size×$size',
                            ),
                            const _StatusDivider(),
                            _BaselineStatus(
                              label: '错误',
                              value: '$_wrongCount次',
                              color: _wrongCount == 0
                                  ? AppColors.green
                                  : AppColors.red,
                            ),
                            const _StatusDivider(),
                            _BaselineStatus(
                              label: '进度',
                              value:
                                  '${((_targetIndex / total) * 100).round()}%',
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            minHeight: 8,
                            value: (_targetIndex / total).clamp(0, 1),
                            backgroundColor: AppColors.primarySoft,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SoftCard(
                    color: AppColors.primarySoft,
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Icon(Icons.lightbulb_rounded, color: AppColors.yellow),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '基线测评只显示当前目标，不提示目标位置，不开启 Combo，不使用强动画。',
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleTap(String value) {
    final target = '${_targetIndex + 1}';
    if (value != target) {
      setState(() {
        _wrongCount += 1;
        _wrongValue = value;
      });
      Future.delayed(const Duration(milliseconds: 260), () {
        if (mounted && _wrongValue == value) {
          setState(() => _wrongValue = null);
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('顺序不对哦，再试一次'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(milliseconds: 900),
        ),
      );
      return;
    }

    final size = _rounds[_roundIndex];
    final total = size * size;
    if (_targetIndex + 1 >= total) {
      if (_roundIndex + 1 >= _rounds.length) {
        _finishBaseline();
        return;
      }
      setState(() {
        _roundIndex += 1;
        _targetIndex = 0;
      });
      return;
    }
    setState(() => _targetIndex += 1);
  }

  void _finishBaseline() {
    final duration = DateTime.now().difference(_startedAt);
    final correctCount = _rounds.fold<int>(
      0,
      (sum, size) => sum + size * size,
    );
    final attempts = correctCount + _wrongCount;
    final accuracy = attempts == 0 ? 1.0 : correctCount / attempts;
    final seconds = max(duration.inSeconds, 1);
    final efficiency = correctCount / seconds;
    final stability = (accuracy * 92 - _wrongCount * 1.5).round().clamp(60, 99);
    final recommendedLevel =
        _wrongCount <= 2 && duration.inSeconds <= 120 ? '5×5 中级' : '4×4 初级';

    AppStateScope.of(context).updateBaselineReport(
      BaselineReport(
        createdAt: DateTime.now(),
        searchEfficiency: efficiency.toStringAsFixed(2),
        accuracy: '${(accuracy * 100).round()}%',
        stability: '$stability分',
        recommendedLevel: recommendedLevel,
      ),
    );
    Navigator.pushReplacementNamed(context, '/baseline-report');
  }
}

class _BaselineGrid extends StatelessWidget {
  const _BaselineGrid({
    required this.values,
    required this.completedValues,
    required this.wrongValue,
    required this.crossAxisCount,
    required this.onTap,
  });

  final List<String> values;
  final Set<String> completedValues;
  final String? wrongValue;
  final int crossAxisCount;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: GridView.builder(
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: values.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: 7,
          crossAxisSpacing: 7,
        ),
        itemBuilder: (context, index) {
          final value = values[index];
          final completed = completedValues.contains(value);
          final error = wrongValue == value;
          return InkWell(
            onTap: completed ? null : () => onTap(value),
            borderRadius: BorderRadius.circular(13),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              decoration: BoxDecoration(
                color: completed
                    ? AppColors.primarySoft
                    : error
                        ? AppColors.alpha(AppColors.red, 0.08)
                        : Colors.white,
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: error
                      ? AppColors.alpha(AppColors.red, 0.65)
                      : AppColors.border,
                  width: error ? 2 : 1,
                ),
              ),
              child: Center(
                child: Text(
                  value,
                  style: TextStyle(
                    color: completed ? AppColors.muted : AppColors.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BaselineStatus extends StatelessWidget {
  const _BaselineStatus({
    required this.label,
    required this.value,
    this.color = AppColors.ink,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusDivider extends StatelessWidget {
  const _StatusDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 42,
      color: AppColors.border,
    );
  }
}
