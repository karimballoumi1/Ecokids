import 'recyclable_object.dart';

enum LevelDifficulty {
  easy,
  medium,
  hard,
  expert,
}

class GameLevel {
  final int levelNumber;
  final String title;
  final String titleAr;
  final LevelDifficulty difficulty;
  final int objectsCount;
  final int timeLimit; // in seconds
  final List<RecyclingCategory> categories;
  final int targetScore;
  final bool isLocked;
  final String description;
  final String descriptionAr;
  final double speed; // Speed multiplier for falling objects

  GameLevel({
    required this.levelNumber,
    required this.title,
    required this.titleAr,
    required this.difficulty,
    required this.objectsCount,
    required this.timeLimit,
    required this.categories,
    required this.targetScore,
    this.isLocked = false,
    required this.description,
    required this.descriptionAr,
    this.speed = 1.0,
  });

  Map<String, dynamic> toJson() => {
        'levelNumber': levelNumber,
        'title': title,
        'titleAr': titleAr,
        'difficulty': difficulty.toString(),
        'objectsCount': objectsCount,
        'timeLimit': timeLimit,
        'categories': categories.map((c) => c.toString()).toList(),
        'targetScore': targetScore,
        'isLocked': isLocked,
        'description': description,
        'descriptionAr': descriptionAr,
        'speed': speed,
      };

  factory GameLevel.fromJson(Map<String, dynamic> json) {
    return GameLevel(
      levelNumber: json['levelNumber'],
      title: json['title'],
      titleAr: json['titleAr'],
      difficulty: LevelDifficulty.values.firstWhere(
        (e) => e.toString() == json['difficulty'],
      ),
      objectsCount: json['objectsCount'],
      timeLimit: json['timeLimit'],
      categories: (json['categories'] as List)
          .map((c) => RecyclingCategory.values.firstWhere(
                (e) => e.toString() == c,
              ))
          .toList(),
      targetScore: json['targetScore'],
      isLocked: json['isLocked'] ?? false,
      description: json['description'],
      descriptionAr: json['descriptionAr'],
      speed: json['speed'] ?? 1.0,
    );
  }
}
