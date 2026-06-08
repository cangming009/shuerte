import 'package:flutter/material.dart';

import '../models/training_session.dart';
import '../models/training_config.dart';
import '../models/training_mode.dart';
import '../models/training_type.dart';
import '../pages/baseline_intro_page.dart';
import '../pages/baseline_report_page.dart';
import '../pages/baseline_test_page.dart';
import '../pages/child_info_page.dart';
import '../pages/main_tabs_page.dart';
import '../pages/result_page.dart';
import '../pages/splash_page.dart';
import '../pages/training_page.dart';
import '../pages/training_prepare_page.dart';
import '../pages/training_type_page.dart';
import '../theme/app_theme.dart';
import 'app_state.dart';

class SchulteApp extends StatefulWidget {
  const SchulteApp({super.key});

  @override
  State<SchulteApp> createState() => _SchulteAppState();
}

class _SchulteAppState extends State<SchulteApp> {
  late final AppState _state;

  @override
  void initState() {
    super.initState();
    _state = AppState();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      state: _state,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: '儿童舒尔特方格',
        theme: buildAppTheme(),
        initialRoute: '/',
        onGenerateRoute: _onGenerateRoute,
      ),
    );
  }

  Route<void> _onGenerateRoute(RouteSettings settings) {
    final Widget page = switch (settings.name) {
      '/' => const SplashPage(),
      '/child-info' => const ChildInfoPage(),
      '/baseline-intro' => const BaselineIntroPage(),
      '/baseline-test' => const BaselineTestPage(),
      '/baseline-report' => const BaselineReportPage(),
      '/main' => MainTabsPage(
          initialIndex: _tabIndexFrom(settings.arguments),
          initialRecordType: _recordTypeFrom(settings.arguments),
        ),
      '/training-types' => const TrainingTypePage(),
      '/training-prepare' => TrainingPreparePage(
          trainingType: _typeFrom(settings.arguments),
        ),
      '/training' => TrainingPage(config: _configFrom(settings.arguments)),
      '/result' => ResultPage(session: _sessionFrom(settings.arguments)),
      _ => const SplashPage(),
    };

    return PageRouteBuilder<void>(
      settings: settings,
      pageBuilder: (_, __, ___) => page,
      transitionDuration: const Duration(milliseconds: 240),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      transitionsBuilder: (_, animation, __, child) {
        final slide = Tween<Offset>(
          begin: const Offset(0.04, 0),
          end: Offset.zero,
        ).animate(CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        ));
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(position: slide, child: child),
        );
      },
    );
  }

  int _tabIndexFrom(Object? arguments) {
    if (arguments is int && arguments >= 0 && arguments <= 2) {
      return arguments;
    }
    if (arguments is TrainingType) {
      return 1;
    }
    return 0;
  }

  TrainingType _recordTypeFrom(Object? arguments) {
    if (arguments is TrainingType) {
      return arguments;
    }
    return TrainingType.number;
  }

  TrainingType _typeFrom(Object? arguments) {
    if (arguments is TrainingSession) {
      return arguments.trainingType;
    }
    if (arguments is TrainingConfig) {
      return arguments.trainingType;
    }
    if (arguments is TrainingType) {
      return arguments;
    }
    return TrainingType.number;
  }

  TrainingConfig _configFrom(Object? arguments) {
    if (arguments is TrainingConfig) {
      return arguments;
    }
    return TrainingConfig(
      trainingType: _typeFrom(arguments),
      mode: TrainingMode.standard,
    );
  }

  TrainingSession _sessionFrom(Object? arguments) {
    if (arguments is TrainingSession) {
      return arguments;
    }
    final type = _typeFrom(arguments);
    return _state.sessions.firstWhere(
      (session) => session.trainingType == type,
      orElse: () => TrainingSession(
        id: 'preview-${DateTime.now().millisecondsSinceEpoch}',
        trainingType: type,
        difficulty: type.defaultDifficulty,
        title: type.title,
        totalItems: type == TrainingType.poem ? 4 : 25,
        correctCount: type == TrainingType.poem ? 4 : 25,
        wrongCount: 1,
        duration: const Duration(seconds: 58),
        accuracy: 0.96,
        averageTimePerItem: type == TrainingType.poem ? 14.5 : 2.32,
        stabilityLevel: 'A+',
        createdAt: DateTime.now(),
      ),
    );
  }
}
