import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../components/app_header.dart';
import '../components/buttons.dart';
import '../components/schulte_scaffold.dart';
import '../components/soft_card.dart';
import '../models/training_config.dart';
import '../models/training_mode.dart';
import '../models/training_type.dart';
import '../testing/app_test_keys.dart';
import '../theme/app_theme.dart';

class TrainingPreparePage extends StatefulWidget {
  const TrainingPreparePage({
    required this.trainingType,
    super.key,
  });

  final TrainingType trainingType;

  @override
  State<TrainingPreparePage> createState() => _TrainingPreparePageState();
}

class _TrainingPreparePageState extends State<TrainingPreparePage> {
  TrainingMode _mode = TrainingMode.standard;
  bool _modeWasChanged = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_modeWasChanged) {
      _mode = AppStateScope.of(context).profile.trainingMode;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accent;

    return SchulteScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppHeader(
            title: '训练准备',
            subtitle: widget.trainingType.title,
            onBack: () => Navigator.pop(context),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SoftCard(
                    color: _soft,
                    borderColor: AppColors.alpha(accent, 0.22),
                    child: Row(
                      children: [
                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Icon(_icon, color: accent, size: 34),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.trainingType.title,
                                style: TextStyle(
                                  color: accent,
                                  fontSize: 21,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.trainingType.subtitle,
                                style: const TextStyle(
                                  color: AppColors.ink,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SoftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _PrepareBlock(title: '训练目标', body: _goalText),
                        const SizedBox(height: 16),
                        _PrepareBlock(title: '训练规则', body: _ruleText),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SoftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          '提示模式',
                          style: TextStyle(
                            color: AppColors.ink,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 12),
                        for (final mode in TrainingMode.values)
                          _ModeOption(
                            mode: mode,
                            selected: _mode == mode,
                            accent: accent,
                            onTap: () => setState(() {
                              _mode = mode;
                              _modeWasChanged = true;
                            }),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  SoftCard(
                    child: Column(
                      children: [
                        _SettingRow(
                          label: '难度',
                          value: widget.trainingType.defaultDifficulty,
                        ),
                        _SettingRow(label: '规格', value: _specText),
                        _SettingRow(label: '提示模式', value: _mode.label),
                        const _SettingRow(label: '训练轮数', value: '2 局'),
                        const _SettingRow(label: '预计用时', value: '约 3 分钟'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          PrimaryButton(
            key: AppTestKeys.trainingPrepareStart,
            label: '开始训练',
            icon: Icons.play_arrow_rounded,
            onPressed: () => Navigator.pushNamed(
              context,
              '/training',
              arguments: TrainingConfig(
                trainingType: widget.trainingType,
                mode: _mode,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            key: AppTestKeys.trainingPrepareHome,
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
    );
  }

  Color get _accent {
    return switch (widget.trainingType) {
      TrainingType.number => AppColors.primary,
      TrainingType.letter => AppColors.green,
      TrainingType.poem => AppColors.orange,
    };
  }

  Color get _soft {
    return switch (widget.trainingType) {
      TrainingType.number => AppColors.primarySoft,
      TrainingType.letter => AppColors.greenSoft,
      TrainingType.poem => AppColors.orangeSoft,
    };
  }

  IconData get _icon {
    return switch (widget.trainingType) {
      TrainingType.number => Icons.grid_on_rounded,
      TrainingType.letter => Icons.abc_rounded,
      TrainingType.poem => Icons.history_edu_rounded,
    };
  }

  String get _goalText {
    return switch (widget.trainingType) {
      TrainingType.number => '按从小到大的顺序找到数字。',
      TrainingType.letter => '按 A 到 Z 的顺序找到字母。',
      TrainingType.poem => '按古诗正确顺序点击诗句。',
    };
  }

  String get _ruleText {
    return switch (widget.trainingType) {
      TrainingType.number => '从 1 开始依次点击，正确后自动进入下一个目标。',
      TrainingType.letter => '从 A 开始依次点击，标准模式不提示目标位置。',
      TrainingType.poem => '按原文顺序选择诗句，选错只在底部轻提示。',
    };
  }

  String get _specText {
    return switch (widget.trainingType) {
      TrainingType.number => '3×3 / 4×4 / 5×5 / 6×6',
      TrainingType.letter => 'A-I / A-P / A-Y / A-Z',
      TrainingType.poem => '10 首常见古诗随机练习',
    };
  }
}

class _ModeOption extends StatelessWidget {
  const _ModeOption({
    required this.mode,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final TrainingMode mode;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: selected ? AppColors.alpha(accent, 0.1) : AppColors.pageTop,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: selected ? accent : AppColors.border),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected ? accent : AppColors.muted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mode.label,
                      style: TextStyle(
                        color: selected ? accent : AppColors.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      mode.description,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PrepareBlock extends StatelessWidget {
  const _PrepareBlock({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.check_circle_rounded, color: AppColors.primary),
        const SizedBox(width: 10),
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
              const SizedBox(height: 4),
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
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.muted,
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.ink,
              fontSize: 14,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}
