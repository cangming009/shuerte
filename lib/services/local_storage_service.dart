import 'dart:convert';
import 'dart:io';

import '../models/baseline_report.dart';
import '../models/child_profile.dart';
import '../models/training_session.dart';

class LocalStorageService {
  const LocalStorageService._();

  static const String _fileName = 'schulte_app_state.json';
  static String? debugFileName;

  static File get _stateFile {
    return File('${Directory.systemTemp.path}/${debugFileName ?? _fileName}');
  }

  static Future<StoredAppState?> load() async {
    try {
      final file = _stateFile;
      if (!await file.exists()) {
        return null;
      }
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return null;
      }
      return StoredAppState.fromJson(Map<String, Object?>.from(decoded));
    } on Object {
      return null;
    }
  }

  static Future<void> save({
    required ChildProfile profile,
    required List<TrainingSession> sessions,
    required BaselineReport? baselineReport,
    required bool hasSeenSplash,
  }) async {
    final state = StoredAppState(
      profile: profile,
      sessions: sessions,
      baselineReport: baselineReport,
      hasSeenSplash: hasSeenSplash,
    );
    final file = _stateFile;
    try {
      await file.writeAsString(jsonEncode(state.toJson()), flush: true);
    } on Object {
      return;
    }
  }

  static Future<void> clear() async {
    try {
      final file = _stateFile;
      if (await file.exists()) {
        await file.delete();
      }
    } on Object {
      return;
    }
  }
}

class StoredAppState {
  const StoredAppState({
    required this.profile,
    required this.sessions,
    required this.baselineReport,
    required this.hasSeenSplash,
  });

  final ChildProfile profile;
  final List<TrainingSession> sessions;
  final BaselineReport? baselineReport;
  final bool hasSeenSplash;

  factory StoredAppState.fromJson(Map<String, Object?> json) {
    final profileJson = json['profile'];
    final sessionList = json['sessions'];
    final baselineJson = json['baselineReport'];
    return StoredAppState(
      profile: profileJson is Map
          ? ChildProfile.fromJson(Map<String, Object?>.from(profileJson))
          : ChildProfile.fallback(),
      sessions: sessionList is List
          ? sessionList
              .whereType<Map>()
              .map((session) => TrainingSession.fromJson(
                    Map<String, Object?>.from(session),
                  ))
              .toList()
          : const [],
      baselineReport: baselineJson is Map
          ? BaselineReport.fromJson(Map<String, Object?>.from(baselineJson))
          : null,
      hasSeenSplash: json['hasSeenSplash'] == true,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'profile': profile.toJson(),
      'sessions': sessions.map((session) => session.toJson()).toList(),
      'baselineReport': baselineReport?.toJson(),
      'hasSeenSplash': hasSeenSplash,
    };
  }
}
