import 'training_mode.dart';
import 'training_type.dart';

class TrainingConfig {
  const TrainingConfig({
    required this.trainingType,
    this.mode = TrainingMode.standard,
  });

  final TrainingType trainingType;
  final TrainingMode mode;
}
