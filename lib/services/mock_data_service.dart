import '../models/baseline_report.dart';
import '../models/child_profile.dart';
import '../models/training_mode.dart';
import '../models/training_session.dart';
import '../models/training_type.dart';

class MockDataService {
  const MockDataService._();

  static ChildProfile childProfile() {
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

  static BaselineReport baselineReport() {
    return BaselineReport(
      createdAt: DateTime.now(),
      searchEfficiency: '1.26',
      accuracy: '92%',
      stability: '85分',
      recommendedLevel: '5×5 入门级',
    );
  }

  static List<TrainingSession> trainingSessions() {
    final now = DateTime.now();
    return [
      TrainingSession(
        id: 's-001',
        trainingType: TrainingType.number,
        difficulty: '5×5 中级',
        title: '数字方格',
        totalItems: 25,
        correctCount: 25,
        wrongCount: 1,
        duration: const Duration(minutes: 1, seconds: 12),
        accuracy: 0.96,
        averageTimePerItem: 2.88,
        stabilityLevel: 'A',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      TrainingSession(
        id: 's-002',
        trainingType: TrainingType.letter,
        difficulty: 'A-Y 进阶',
        title: '字母方格',
        totalItems: 25,
        correctCount: 23,
        wrongCount: 2,
        duration: const Duration(minutes: 1, seconds: 35),
        accuracy: 0.92,
        averageTimePerItem: 3.8,
        stabilityLevel: 'B+',
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
      ),
      TrainingSession(
        id: 's-003',
        trainingType: TrainingType.poem,
        difficulty: '诗句排序',
        title: '古诗排序',
        totalItems: 4,
        correctCount: 4,
        wrongCount: 0,
        duration: const Duration(seconds: 48),
        accuracy: 1,
        averageTimePerItem: 12,
        stabilityLevel: 'A+',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      TrainingSession(
        id: 's-004',
        trainingType: TrainingType.number,
        difficulty: '4×4 初级',
        title: '数字方格',
        totalItems: 16,
        correctCount: 16,
        wrongCount: 0,
        duration: const Duration(seconds: 52),
        accuracy: 1,
        averageTimePerItem: 3.25,
        stabilityLevel: 'A+',
        createdAt: now.subtract(const Duration(days: 3)),
      ),
    ];
  }
}
