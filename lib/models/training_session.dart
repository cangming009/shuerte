import 'training_type.dart';

class TrainingSession {
  const TrainingSession({
    required this.id,
    required this.trainingType,
    required this.difficulty,
    required this.title,
    required this.totalItems,
    required this.correctCount,
    required this.wrongCount,
    required this.duration,
    required this.accuracy,
    required this.averageTimePerItem,
    required this.stabilityLevel,
    required this.createdAt,
  });

  final String id;
  final TrainingType trainingType;
  final String difficulty;
  final String title;
  final int totalItems;
  final int correctCount;
  final int wrongCount;
  final Duration duration;
  final double accuracy;
  final double averageTimePerItem;
  final String stabilityLevel;
  final DateTime createdAt;

  factory TrainingSession.fromJson(Map<String, Object?> json) {
    return TrainingSession(
      id: json['id'] as String? ?? 'session-restored',
      trainingType: TrainingTypeText.fromStorageKey(
        json['trainingType'] as String?,
      ),
      difficulty: json['difficulty'] as String? ?? '5×5 中级',
      title: json['title'] as String? ?? '数字方格',
      totalItems: json['totalItems'] as int? ?? 25,
      correctCount: json['correctCount'] as int? ?? 0,
      wrongCount: json['wrongCount'] as int? ?? 0,
      duration: Duration(milliseconds: json['durationMs'] as int? ?? 0),
      accuracy: (json['accuracy'] as num?)?.toDouble() ?? 1,
      averageTimePerItem: (json['averageTimePerItem'] as num?)?.toDouble() ?? 0,
      stabilityLevel: json['stabilityLevel'] as String? ?? 'A',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'trainingType': trainingType.storageKey,
      'difficulty': difficulty,
      'title': title,
      'totalItems': totalItems,
      'correctCount': correctCount,
      'wrongCount': wrongCount,
      'durationMs': duration.inMilliseconds,
      'accuracy': accuracy,
      'averageTimePerItem': averageTimePerItem,
      'stabilityLevel': stabilityLevel,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
