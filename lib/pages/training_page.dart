import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app/app_state.dart';
import '../components/app_header.dart';
import '../components/schulte_scaffold.dart';
import '../components/soft_card.dart';
import '../models/poem.dart';
import '../models/training_config.dart';
import '../models/training_mode.dart';
import '../models/training_session.dart';
import '../models/training_type.dart';
import '../services/poem_data_service.dart';
import '../testing/app_test_keys.dart';
import '../theme/app_theme.dart';

class TrainingPage extends StatefulWidget {
  const TrainingPage({
    required this.config,
    super.key,
  });

  final TrainingConfig config;

  @override
  State<TrainingPage> createState() => _TrainingPageState();
}

class _TrainingPageState extends State<TrainingPage> {
  late final DateTime _startedAt;
  late final _TrainingSetup _setup;
  Timer? _timer;
  Timer? _correctFeedbackTimer;
  Timer? _wrongPhaseTimer;
  Timer? _wrongClearTimer;
  Duration _elapsed = Duration.zero;
  int _currentIndex = 0;
  int _wrongCount = 0;
  int _wrongPhase = 0;
  bool _paused = false;
  String? _justCompletedValue;
  String? _wrongValue;

  TrainingType get _trainingType => widget.config.trainingType;
  TrainingMode get _mode => widget.config.mode;

  @override
  void initState() {
    super.initState();
    _startedAt = DateTime.now();
    _setup = _TrainingSetup.forType(_trainingType);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_paused && mounted) {
        final now = DateTime.now();
        setState(() => _elapsed = now.difference(_startedAt));
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _correctFeedbackTimer?.cancel();
    _wrongPhaseTimer?.cancel();
    _wrongClearTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accent;
    final progress = _currentIndex / _setup.targets.length;

    return SchulteScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppHeader(
            title: _setup.difficultyLabel,
            subtitle: _currentIndex >= _setup.targets.length
                ? '训练完成'
                : '${_trainingType.title} · ${_formatDuration(_elapsed)}',
            onBack: () => _confirmExit(),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  identifier: AppTestKeys.semanticId(AppTestKeys.trainingPause),
                  label: '暂停',
                  button: true,
                  child: IconButton(
                    key: AppTestKeys.trainingPause,
                    onPressed: _showPauseDialog,
                    icon: const Icon(Icons.pause_circle_filled_rounded),
                    color: AppColors.ink,
                    tooltip: '暂停',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SoftCard(
                    color: AppColors.pageTop,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _TargetGuide(
                          trainingType: _trainingType,
                          mode: _mode,
                          target: _target,
                          poem: _setup.poem,
                          index: _currentIndex,
                        ),
                        const SizedBox(height: 14),
                        if (_trainingType == TrainingType.poem)
                          _PoemTrainingList(
                            lines: _setup.displayItems,
                            completedValues:
                                _setup.targets.take(_currentIndex).toSet(),
                            targets: _setup.targets,
                            justCompletedValue: _justCompletedValue,
                            wrongValue: _wrongValue,
                            wrongPhase: _wrongPhase,
                            onTap: _handleTap,
                          )
                        else
                          _TrainingGrid(
                            values: _setup.displayItems,
                            completedValues:
                                _setup.targets.take(_currentIndex).toSet(),
                            crossAxisCount: _setup.crossAxisCount,
                            accent: accent,
                            justCompletedValue: _justCompletedValue,
                            wrongValue: _wrongValue,
                            wrongPhase: _wrongPhase,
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
                            _StatusTile(
                              label: '用时',
                              value: _formatDuration(_elapsed),
                            ),
                            const _StatusDivider(),
                            _StatusTile(
                              label: '错误',
                              value: '$_wrongCount次',
                              color: _wrongCount == 0
                                  ? AppColors.green
                                  : AppColors.red,
                            ),
                            const _StatusDivider(),
                            _StatusTile(
                              label: '进度',
                              value: '${(progress * 100).round()}%',
                              color: accent,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            minHeight: 8,
                            value: progress.clamp(0, 1),
                            backgroundColor: AppColors.primarySoft,
                            valueColor: AlwaysStoppedAnimation<Color>(accent),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  SoftCard(
                    color: _hintColor,
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.lightbulb_rounded,
                          color: AppColors.yellow,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _hintText,
                            style: const TextStyle(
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

  String get _target {
    if (_currentIndex >= _setup.targets.length) {
      return '';
    }
    return _setup.targets[_currentIndex];
  }

  String get _hintText {
    return switch (_trainingType) {
      TrainingType.number => '从 1 开始，按顺序点击；标准模式不会提示目标位置。',
      TrainingType.letter => '按 A 到 Z 顺序寻找，先稳住准确率再提速。',
      TrainingType.poem => '按古诗正确顺序点击诗句，错误只会在底部轻提示。',
    };
  }

  Color get _accent {
    return switch (_trainingType) {
      TrainingType.number => AppColors.primary,
      TrainingType.letter => AppColors.green,
      TrainingType.poem => AppColors.orange,
    };
  }

  Color get _hintColor {
    return switch (_trainingType) {
      TrainingType.number => AppColors.primarySoft,
      TrainingType.letter => AppColors.greenSoft,
      TrainingType.poem => AppColors.orangeSoft,
    };
  }

  void _handleTap(String value) {
    if (_paused || _currentIndex >= _setup.targets.length) {
      return;
    }

    if (value != _target) {
      _handleWrongTap(value);
      return;
    }

    _handleCorrectTap(value);
  }

  void _handleCorrectTap(String value) {
    final profile = AppStateScope.of(context).profile;
    if (profile.vibrationEnabled) {
      HapticFeedback.lightImpact();
    }

    _correctFeedbackTimer?.cancel();
    setState(() {
      _justCompletedValue = value;
      _currentIndex += 1;
    });

    _correctFeedbackTimer = Timer(const Duration(milliseconds: 320), () {
      if (mounted) {
        setState(() => _justCompletedValue = null);
      }
    });

    if (_currentIndex >= _setup.targets.length) {
      Timer(const Duration(milliseconds: 260), _finishTraining);
    }
  }

  void _handleWrongTap(String value) {
    final profile = AppStateScope.of(context).profile;
    if (profile.vibrationEnabled) {
      HapticFeedback.mediumImpact();
    }

    _wrongPhaseTimer?.cancel();
    _wrongClearTimer?.cancel();
    setState(() {
      _wrongCount += 1;
      _wrongValue = value;
      _wrongPhase = 0;
    });

    _wrongPhaseTimer = Timer(const Duration(milliseconds: 110), () {
      if (mounted && _wrongValue == value) {
        setState(() => _wrongPhase = 1);
      }
    });
    _wrongClearTimer = Timer(const Duration(milliseconds: 280), () {
      if (mounted && _wrongValue == value) {
        setState(() {
          _wrongValue = null;
          _wrongPhase = 0;
        });
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('顺序不对哦，再试一次'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(milliseconds: 900),
      ),
    );
  }

  void _finishTraining() {
    if (!mounted) {
      return;
    }
    _timer?.cancel();
    final duration = DateTime.now().difference(_startedAt);
    final totalAttempts = _setup.targets.length + _wrongCount;
    final accuracy =
        totalAttempts == 0 ? 1.0 : _setup.targets.length / totalAttempts;
    final session = TrainingSession(
      id: 'session-${DateTime.now().millisecondsSinceEpoch}',
      trainingType: _trainingType,
      difficulty: _setup.difficultyLabel,
      title: _trainingType.title,
      totalItems: _setup.targets.length,
      correctCount: _setup.targets.length,
      wrongCount: _wrongCount,
      duration: duration,
      accuracy: accuracy,
      averageTimePerItem:
          duration.inMilliseconds / 1000 / _setup.targets.length,
      stabilityLevel: _stabilityLevel(accuracy, _wrongCount),
      createdAt: DateTime.now(),
    );
    AppStateScope.of(context).addTrainingSession(session);
    Navigator.pushReplacementNamed(context, '/result', arguments: session);
  }

  String _stabilityLevel(double accuracy, int wrongCount) {
    if (wrongCount == 0 && accuracy >= 0.98) {
      return 'A+';
    }
    if (accuracy >= 0.95) {
      return 'A';
    }
    if (accuracy >= 0.90) {
      return 'B+';
    }
    if (accuracy >= 0.80) {
      return 'B';
    }
    return 'C';
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes.toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  Future<void> _showPauseDialog() async {
    setState(() => _paused = true);
    final action = await showDialog<_PauseAction>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('训练已暂停'),
          content: const Text('是否继续本次训练？'),
          actions: [
            Semantics(
              identifier: AppTestKeys.semanticId(AppTestKeys.dialogPauseResume),
              label: '继续训练',
              button: true,
              child: TextButton(
                key: AppTestKeys.dialogPauseResume,
                onPressed: () =>
                    Navigator.pop(dialogContext, _PauseAction.resume),
                child: const Text('继续训练'),
              ),
            ),
            Semantics(
              identifier: AppTestKeys.semanticId(AppTestKeys.dialogPauseEnd),
              label: '结束训练',
              button: true,
              child: TextButton(
                key: AppTestKeys.dialogPauseEnd,
                onPressed: () => Navigator.pop(dialogContext, _PauseAction.end),
                child: const Text('结束训练'),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted) {
      return;
    }
    if (action == _PauseAction.end) {
      await _confirmExit(keepPaused: true);
      return;
    }
    setState(() => _paused = false);
  }

  Future<void> _confirmExit({bool keepPaused = false}) async {
    if (!keepPaused) {
      setState(() => _paused = true);
    }
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('确定结束本局训练？'),
          content: const Text('本次训练进度将不会保存。'),
          actions: [
            Semantics(
              identifier: AppTestKeys.semanticId(AppTestKeys.dialogExitCancel),
              label: '取消',
              button: true,
              child: TextButton(
                key: AppTestKeys.dialogExitCancel,
                onPressed: () => Navigator.pop(dialogContext, false),
                child: const Text('取消'),
              ),
            ),
            Semantics(
              identifier: AppTestKeys.semanticId(AppTestKeys.dialogExitConfirm),
              label: '确认结束',
              button: true,
              child: TextButton(
                key: AppTestKeys.dialogExitConfirm,
                onPressed: () => Navigator.pop(dialogContext, true),
                child: const Text('确认结束'),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted) {
      return;
    }
    if (shouldExit == true) {
      Navigator.pushNamedAndRemoveUntil(context, '/main', (route) => false);
      return;
    }
    setState(() => _paused = false);
  }
}

enum _PauseAction {
  resume,
  end,
}

class _TrainingSetup {
  const _TrainingSetup({
    required this.targets,
    required this.displayItems,
    required this.crossAxisCount,
    required this.difficultyLabel,
    this.poem,
  });

  final List<String> targets;
  final List<String> displayItems;
  final int crossAxisCount;
  final String difficultyLabel;
  final Poem? poem;

  factory _TrainingSetup.forType(TrainingType type) {
    return switch (type) {
      TrainingType.number => _numberSetup(),
      TrainingType.letter => _letterSetup(),
      TrainingType.poem => _poemSetup(),
    };
  }

  static _TrainingSetup _numberSetup() {
    final targets = List.generate(25, (index) => '${index + 1}');
    final displayItems = [...targets]..shuffle(Random());
    return _TrainingSetup(
      targets: targets,
      displayItems: displayItems,
      crossAxisCount: 5,
      difficultyLabel: TrainingType.number.defaultDifficulty,
    );
  }

  static _TrainingSetup _letterSetup() {
    final targets =
        List.generate(25, (index) => String.fromCharCode(65 + index));
    final displayItems = [...targets]..shuffle(Random());
    return _TrainingSetup(
      targets: targets,
      displayItems: displayItems,
      crossAxisCount: 5,
      difficultyLabel: TrainingType.letter.defaultDifficulty,
    );
  }

  static _TrainingSetup _poemSetup() {
    final poem = PoemDataService.randomPoem();
    final displayItems = [...poem.lines]..shuffle(Random());
    return _TrainingSetup(
      targets: poem.lines,
      displayItems: displayItems,
      crossAxisCount: 1,
      difficultyLabel: poem.title,
      poem: poem,
    );
  }
}

class _TargetGuide extends StatelessWidget {
  const _TargetGuide({
    required this.trainingType,
    required this.mode,
    required this.target,
    required this.index,
    this.poem,
  });

  final TrainingType trainingType;
  final TrainingMode mode;
  final String target;
  final int index;
  final Poem? poem;

  @override
  Widget build(BuildContext context) {
    if (mode == TrainingMode.challenge) {
      return Column(
        children: [
          Text(
            trainingType == TrainingType.poem ? '请点击下一句' : '按顺序继续',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            trainingType == TrainingType.poem
                ? '${poem?.displayTitle ?? '古诗'} · 第 ${index + 1} 句'
                : '当前目标：$target',
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      );
    }

    final text = switch (trainingType) {
      TrainingType.number => '找到：$target',
      TrainingType.letter => '找到：$target',
      TrainingType.poem => '${poem?.displayTitle ?? '古诗'} 请选择第 ${index + 1} 句',
    };
    return Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: AppColors.ink,
        fontSize: 18,
        fontWeight: FontWeight.w900,
      ),
    );
  }
}

class _TrainingGrid extends StatelessWidget {
  const _TrainingGrid({
    required this.values,
    required this.completedValues,
    required this.crossAxisCount,
    required this.accent,
    required this.justCompletedValue,
    required this.wrongValue,
    required this.wrongPhase,
    required this.onTap,
  });

  final List<String> values;
  final Set<String> completedValues;
  final int crossAxisCount;
  final Color accent;
  final String? justCompletedValue;
  final String? wrongValue;
  final int wrongPhase;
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
          final justCompleted = justCompletedValue == value;
          final error = wrongValue == value;
          final shift = error ? (wrongPhase == 0 ? -4.0 : 4.0) : 0.0;
          return Transform.translate(
            offset: Offset(shift, 0),
            child: InkWell(
              onTap: completed ? null : () => onTap(value),
              borderRadius: BorderRadius.circular(13),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 120),
                decoration: BoxDecoration(
                  color: justCompleted
                      ? accent
                      : completed
                          ? AppColors.alpha(accent, 0.1)
                          : error
                              ? AppColors.alpha(AppColors.red, 0.08)
                              : Colors.white,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: error
                        ? AppColors.alpha(AppColors.red, 0.65)
                        : AppColors.alpha(accent, 0.2),
                    width: error ? 2 : 1,
                  ),
                ),
                child: Center(
                  child: Text(
                    value,
                    style: TextStyle(
                      color: justCompleted
                          ? Colors.white
                          : completed
                              ? AppColors.muted
                              : AppColors.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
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

class _PoemTrainingList extends StatelessWidget {
  const _PoemTrainingList({
    required this.lines,
    required this.completedValues,
    required this.targets,
    required this.justCompletedValue,
    required this.wrongValue,
    required this.wrongPhase,
    required this.onTap,
  });

  final List<String> lines;
  final Set<String> completedValues;
  final List<String> targets;
  final String? justCompletedValue;
  final String? wrongValue;
  final int wrongPhase;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(lines.length, (index) {
        final line = lines[index];
        final completed = completedValues.contains(line);
        final justCompleted = justCompletedValue == line;
        final error = wrongValue == line;
        final shift = error ? (wrongPhase == 0 ? -4.0 : 4.0) : 0.0;
        final originalIndex = targets.indexOf(line) + 1;
        return Transform.translate(
          offset: Offset(shift, 0),
          child: InkWell(
            onTap: completed ? null : () => onTap(line),
            borderRadius: BorderRadius.circular(16),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: justCompleted
                    ? AppColors.orange
                    : completed
                        ? AppColors.orangeSoft
                        : error
                            ? AppColors.alpha(AppColors.red, 0.08)
                            : AppColors.pageTop,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: error
                      ? AppColors.alpha(AppColors.red, 0.65)
                      : AppColors.border,
                  width: error ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: justCompleted || completed
                          ? AppColors.orange
                          : Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.alpha(AppColors.orange, 0.3),
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '$originalIndex',
                        style: TextStyle(
                          color: justCompleted || completed
                              ? Colors.white
                              : AppColors.orange,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      line,
                      style: TextStyle(
                        color: justCompleted ? Colors.white : AppColors.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _StatusTile extends StatelessWidget {
  const _StatusTile({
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
