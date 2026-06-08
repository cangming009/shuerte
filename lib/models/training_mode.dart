enum TrainingMode {
  beginner,
  standard,
  challenge,
}

extension TrainingModeText on TrainingMode {
  String get label {
    return switch (this) {
      TrainingMode.beginner => '入门',
      TrainingMode.standard => '标准',
      TrainingMode.challenge => '挑战',
    };
  }

  String get description {
    return switch (this) {
      TrainingMode.beginner => '显示当前目标，必要时给节奏提醒',
      TrainingMode.standard => '显示当前目标，不提示目标位置',
      TrainingMode.challenge => '弱化目标显示，不提示目标位置',
    };
  }

  String get storageKey {
    return switch (this) {
      TrainingMode.beginner => 'beginner',
      TrainingMode.standard => 'standard',
      TrainingMode.challenge => 'challenge',
    };
  }

  static TrainingMode fromStorageKey(String? key) {
    return switch (key) {
      'beginner' => TrainingMode.beginner,
      'challenge' => TrainingMode.challenge,
      _ => TrainingMode.standard,
    };
  }
}
