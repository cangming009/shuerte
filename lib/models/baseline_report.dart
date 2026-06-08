class BaselineReport {
  const BaselineReport({
    required this.createdAt,
    required this.searchEfficiency,
    required this.accuracy,
    required this.stability,
    required this.recommendedLevel,
  });

  final DateTime createdAt;
  final String searchEfficiency;
  final String accuracy;
  final String stability;
  final String recommendedLevel;

  factory BaselineReport.fromJson(Map<String, Object?> json) {
    return BaselineReport(
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      searchEfficiency: json['searchEfficiency'] as String? ?? '1.00',
      accuracy: json['accuracy'] as String? ?? '100%',
      stability: json['stability'] as String? ?? '80分',
      recommendedLevel: json['recommendedLevel'] as String? ?? '5×5 中级',
    );
  }

  Map<String, Object?> toJson() {
    return {
      'createdAt': createdAt.toIso8601String(),
      'searchEfficiency': searchEfficiency,
      'accuracy': accuracy,
      'stability': stability,
      'recommendedLevel': recommendedLevel,
    };
  }
}
