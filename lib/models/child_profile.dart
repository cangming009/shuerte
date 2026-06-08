import 'training_mode.dart';

class ChildProfile {
  const ChildProfile({
    required this.nickname,
    required this.age,
    required this.avatar,
    required this.defaultDifficulty,
    required this.dailyDuration,
    required this.soundEnabled,
    required this.vibrationEnabled,
    required this.trainingMode,
  });

  final String nickname;
  final int age;
  final String avatar;
  final String defaultDifficulty;
  final int dailyDuration;
  final bool soundEnabled;
  final bool vibrationEnabled;
  final TrainingMode trainingMode;

  factory ChildProfile.fallback() {
    return const ChildProfile(
      nickname: '小星星',
      age: 8,
      avatar: 'assets/images/astronaut_child.png',
      defaultDifficulty: '5×5 中级',
      dailyDuration: 15,
      soundEnabled: false,
      vibrationEnabled: true,
      trainingMode: TrainingMode.standard,
    );
  }

  factory ChildProfile.fromJson(Map<String, Object?> json) {
    return ChildProfile(
      nickname: json['nickname'] as String? ?? '小星星',
      age: json['age'] as int? ?? 8,
      avatar: json['avatar'] as String? ?? 'assets/images/astronaut_child.png',
      defaultDifficulty: json['defaultDifficulty'] as String? ?? '5×5 中级',
      dailyDuration: json['dailyDuration'] as int? ?? 15,
      soundEnabled: json['soundEnabled'] as bool? ?? false,
      vibrationEnabled: json['vibrationEnabled'] as bool? ?? true,
      trainingMode: TrainingModeText.fromStorageKey(
        json['trainingMode'] as String?,
      ),
    );
  }

  ChildProfile copyWith({
    String? nickname,
    int? age,
    String? avatar,
    String? defaultDifficulty,
    int? dailyDuration,
    bool? soundEnabled,
    bool? vibrationEnabled,
    TrainingMode? trainingMode,
  }) {
    return ChildProfile(
      nickname: nickname ?? this.nickname,
      age: age ?? this.age,
      avatar: avatar ?? this.avatar,
      defaultDifficulty: defaultDifficulty ?? this.defaultDifficulty,
      dailyDuration: dailyDuration ?? this.dailyDuration,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      trainingMode: trainingMode ?? this.trainingMode,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'nickname': nickname,
      'age': age,
      'avatar': avatar,
      'defaultDifficulty': defaultDifficulty,
      'dailyDuration': dailyDuration,
      'soundEnabled': soundEnabled,
      'vibrationEnabled': vibrationEnabled,
      'trainingMode': trainingMode.storageKey,
    };
  }
}
