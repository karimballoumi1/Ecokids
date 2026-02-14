class TreeState {
  final String id;
  final DateTime timestamp;
  final String treeType;
  final Map<String, dynamic> healthMetrics;
  final String? imagePath;
  final String? advice;
  final double? healthScore;

  TreeState({
    required this.id,
    required this.timestamp,
    required this.treeType,
    required this.healthMetrics,
    this.imagePath,
    this.advice,
    this.healthScore,
  });

  // Create a copy of this object with the given fields replaced with the new values
  TreeState copyWith({
    String? id,
    DateTime? timestamp,
    String? treeType,
    Map<String, dynamic>? healthMetrics,
    String? imagePath,
    String? advice,
    double? healthScore,
  }) {
    return TreeState(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      treeType: treeType ?? this.treeType,
      healthMetrics: healthMetrics ?? Map<String, dynamic>.from(this.healthMetrics),
      imagePath: imagePath ?? this.imagePath,
      advice: advice ?? this.advice,
      healthScore: healthScore ?? this.healthScore,
    );
  }

  // Convert to Map for database operations
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'treeType': treeType,
      'healthMetrics': healthMetrics,
      'imagePath': imagePath,
      'geminiAdvice': advice,
      'healthScore': healthScore,
    };
  }

  // Create from Map
  factory TreeState.fromMap(Map<String, dynamic> map) {
    return TreeState(
      id: map['id'] as String,
      timestamp: DateTime.parse(map['timestamp'] as String),
      treeType: map['treeType'] as String,
      healthMetrics: Map<String, dynamic>.from(map['healthMetrics'] as Map),
      imagePath: map['imagePath'] as String?,
      advice: (map['advice'] ?? map['geminiAdvice']) as String?,
      healthScore: (map['healthScore'] as num?)?.toDouble(),
    );
  }
}
