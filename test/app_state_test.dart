import 'package:flutter_test/flutter_test.dart';
import 'package:shuerte/app/app_state.dart';
import 'package:shuerte/models/training_session.dart';
import 'package:shuerte/models/training_type.dart';
import 'package:shuerte/services/local_storage_service.dart';

void main() {
  setUpAll(() {
    LocalStorageService.debugFileName = 'schulte_app_state_app_test.json';
  });

  setUp(() async {
    await LocalStorageService.clear();
  });

  tearDown(() async {
    await LocalStorageService.clear();
  });

  test('starts without mock training sessions when local storage is empty',
      () async {
    final state = AppState();
    await _waitForRestore(state);

    expect(state.sessions, isEmpty);

    state.dispose();
  });

  test('persists completed training sessions for the next app launch',
      () async {
    final state = AppState();
    await _waitForRestore(state);

    final session = _trainingSession(id: 'real-session');
    state.addTrainingSession(session);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    state.dispose();

    final restored = AppState();
    await _waitForRestore(restored);

    expect(restored.sessions, hasLength(1));
    expect(restored.sessions.single.id, 'real-session');
    expect(restored.sessions.single.trainingType, TrainingType.number);

    restored.dispose();
  });

  test('persists splash completion for the next app launch', () async {
    final state = AppState();
    await _waitForRestore(state);

    expect(state.hasSeenSplash, isFalse);

    await state.markSplashSeen();
    state.dispose();

    final restored = AppState();
    await _waitForRestore(restored);

    expect(restored.hasSeenSplash, isTrue);

    restored.dispose();
  });
}

Future<void> _waitForRestore(AppState state) async {
  for (var i = 0; i < 20; i += 1) {
    if (state.storageReady) {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  fail('AppState did not finish restoring local storage.');
}

TrainingSession _trainingSession({required String id}) {
  return TrainingSession(
    id: id,
    trainingType: TrainingType.number,
    difficulty: '5×5 中级',
    title: '数字方格',
    totalItems: 25,
    correctCount: 25,
    wrongCount: 1,
    duration: const Duration(seconds: 38),
    accuracy: 25 / 26,
    averageTimePerItem: 1.52,
    stabilityLevel: 'A',
    createdAt: DateTime(2026, 6, 6, 18),
  );
}
