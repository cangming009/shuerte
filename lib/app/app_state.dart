import 'package:flutter/widgets.dart';

import '../models/baseline_report.dart';
import '../models/child_profile.dart';
import '../models/training_mode.dart';
import '../models/training_session.dart';
import '../services/local_storage_service.dart';

class AppState extends ChangeNotifier {
  AppState()
      : profile = ChildProfile.fallback(),
        sessions = <TrainingSession>[] {
    _restore();
  }

  ChildProfile profile;
  BaselineReport? baselineReport;
  final List<TrainingSession> sessions;
  bool hasSeenSplash = false;
  bool storageReady = false;

  bool get hasBaselineReport => baselineReport != null;

  bool get hasEnoughGrowthData {
    return hasBaselineReport || sessions.length >= 4;
  }

  bool get hasAnyTrainingData => sessions.isNotEmpty;

  void updateProfile({required String nickname, required int age}) {
    profile = profile.copyWith(nickname: nickname, age: age);
    notifyListeners();
    _persist();
  }

  void updateSettings({
    String? defaultDifficulty,
    int? dailyDuration,
    bool? soundEnabled,
    bool? vibrationEnabled,
    TrainingMode? trainingMode,
  }) {
    profile = profile.copyWith(
      defaultDifficulty: defaultDifficulty,
      dailyDuration: dailyDuration,
      soundEnabled: soundEnabled,
      vibrationEnabled: vibrationEnabled,
      trainingMode: trainingMode,
    );
    notifyListeners();
    _persist();
  }

  void updateBaselineReport(BaselineReport report) {
    baselineReport = report;
    notifyListeners();
    _persist();
  }

  Future<void> markSplashSeen() async {
    if (!hasSeenSplash) {
      hasSeenSplash = true;
      notifyListeners();
    }
    await _persist();
  }

  void addTrainingSession(TrainingSession session) {
    sessions.insert(0, session);
    notifyListeners();
    _persist();
  }

  void clearTrainingSessions() {
    sessions.clear();
    notifyListeners();
    _persist();
  }

  Future<void> resetLocalState() async {
    await LocalStorageService.clear();
    profile = ChildProfile.fallback();
    baselineReport = null;
    sessions.clear();
    hasSeenSplash = false;
    notifyListeners();
    _persist();
  }

  Future<void> _restore() async {
    final stored = await LocalStorageService.load();
    if (stored != null) {
      profile = stored.profile;
      baselineReport = stored.baselineReport;
      hasSeenSplash = stored.hasSeenSplash;
      sessions
        ..clear()
        ..addAll(stored.sessions);
    }
    storageReady = true;
    notifyListeners();
  }

  Future<void> _persist() async {
    await LocalStorageService.save(
      profile: profile,
      sessions: sessions,
      baselineReport: baselineReport,
      hasSeenSplash: hasSeenSplash,
    );
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    required AppState state,
    required super.child,
    super.key,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope was not found in the widget tree.');
    return scope!.notifier!;
  }
}
