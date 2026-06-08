enum TrainingType {
  number,
  letter,
  poem,
}

extension TrainingTypeText on TrainingType {
  String get title {
    return switch (this) {
      TrainingType.number => '数字方格',
      TrainingType.letter => '字母方格',
      TrainingType.poem => '古诗排序',
    };
  }

  String get subtitle {
    return switch (this) {
      TrainingType.number => '提升数字搜索能力',
      TrainingType.letter => '提升字母检索能力',
      TrainingType.poem => '提升语言记忆能力',
    };
  }

  String get supportText {
    return switch (this) {
      TrainingType.number => '3×3 / 4×4 / 5×5 / 6×6',
      TrainingType.letter => 'A-I / A-P / A-Y / A-Z',
      TrainingType.poem => '诗句排序 / 句内字序',
    };
  }

  String get defaultDifficulty {
    return switch (this) {
      TrainingType.number => '5×5 中级',
      TrainingType.letter => 'A-Y 进阶',
      TrainingType.poem => '诗句排序',
    };
  }

  String get storageKey {
    return switch (this) {
      TrainingType.number => 'number',
      TrainingType.letter => 'letter',
      TrainingType.poem => 'poem',
    };
  }

  static TrainingType fromStorageKey(String? key) {
    return switch (key) {
      'letter' => TrainingType.letter,
      'poem' => TrainingType.poem,
      _ => TrainingType.number,
    };
  }
}
