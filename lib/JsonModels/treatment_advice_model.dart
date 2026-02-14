class TreatmentAdviceModel {
  final String detectedClass;
  final double confidence;
  final String aiAdvice;
  final DateTime timestamp;

  TreatmentAdviceModel({
    required this.detectedClass,
    required this.confidence,
    required this.aiAdvice,
    required this.timestamp,
  });

  factory TreatmentAdviceModel.fromMap(Map<String, dynamic> json) =>
      TreatmentAdviceModel(
        detectedClass: json["detectedClass"],
        confidence: json["confidence"],
        aiAdvice: json["aiAdvice"],
        timestamp: DateTime.parse(json["timestamp"]),
      );

  Map<String, dynamic> toMap() => {
        "detectedClass": detectedClass,
        "confidence": confidence,
        "aiAdvice": aiAdvice,
        "timestamp": timestamp.toIso8601String(),
      };
}
