import 'package:flutter/widgets.dart';

abstract final class AppTestKeys {
  static const splashStart = ValueKey<String>('splash.start');
  static const homeStartDaily = ValueKey<String>('home.startDaily');
  static const homeAssessmentEntry = ValueKey<String>('home.assessment.entry');
  static const homeTrainingTypes = ValueKey<String>('home.trainingTypes.open');
  static const homeTrainingNumber = ValueKey<String>('home.training.number');
  static const homeTrainingLetter = ValueKey<String>('home.training.letter');
  static const homeTrainingPoem = ValueKey<String>('home.training.poem');

  static const baselineIntroStart = ValueKey<String>('baseline.intro.start');
  static const baselineReportHome = ValueKey<String>('baseline.report.home');

  static const trainingPrepareStart =
      ValueKey<String>('training.prepare.start');
  static const trainingPrepareHome = ValueKey<String>('training.prepare.home');
  static const trainingPause = ValueKey<String>('training.pause');
  static const dialogPauseResume = ValueKey<String>('dialog.pause.resume');
  static const dialogPauseEnd = ValueKey<String>('dialog.pause.end');
  static const dialogExitCancel = ValueKey<String>('dialog.exit.cancel');
  static const dialogExitConfirm = ValueKey<String>('dialog.exit.confirm');

  static const resultRetry = ValueKey<String>('result.retry');
  static const resultRecords = ValueKey<String>('result.records');
  static const resultHome = ValueKey<String>('result.home');

  static const bottomHome = ValueKey<String>('bottom.home');
  static const bottomRecords = ValueKey<String>('bottom.records');
  static const bottomProfile = ValueKey<String>('bottom.profile');

  static String? semanticId(Key? key) {
    if (key is ValueKey<String>) {
      return key.value;
    }
    return null;
  }

  static ValueKey<String> trainingType(String typeName) {
    return ValueKey<String>('trainingType.$typeName');
  }
}
