class LevelConfig {
  final int level;
  final double pipeSpeed;
  final double gapSize;
  final double gravity;
  final bool verticalMovement;
  final double oscillationSpeed;
  
  const LevelConfig({
    required this.level,
    required this.pipeSpeed,
    required this.gapSize,
    required this.gravity,
    this.verticalMovement = false,
    this.oscillationSpeed = 1.0,
  });
}

class LevelManager {
  int currentLevel = 1;
  
  static const List<LevelConfig> levels = [
    // Level 1 - Easy
    LevelConfig(
      level: 1,
      pipeSpeed: 120.0,
      gapSize: 180.0,
      gravity: 800.0,
    ),
    
    // Level 2 - Faster pipes
    LevelConfig(
      level: 2,
      pipeSpeed: 150.0,
      gapSize: 180.0,
      gravity: 800.0,
    ),
    
    // Level 3 - Smaller gap
    LevelConfig(
      level: 3,
      pipeSpeed: 150.0,
      gapSize: 160.0,
      gravity: 800.0,
    ),
    
    // Level 4 - Speed + gap reduction
    LevelConfig(
      level: 4,
      pipeSpeed: 180.0,
      gapSize: 150.0,
      gravity: 800.0,
    ),
    
    // Level 5 - Slightly moving pipes
    LevelConfig(
      level: 5,
      pipeSpeed: 180.0,
      gapSize: 150.0,
      gravity: 800.0,
      verticalMovement: true,
      oscillationSpeed: 0.5,
    ),
    
    // Level 6 - Increased gravity
    LevelConfig(
      level: 6,
      pipeSpeed: 180.0,
      gapSize: 150.0,
      gravity: 900.0,
      verticalMovement: true,
      oscillationSpeed: 0.5,
    ),
    
    // Level 7 - Random vertical movement
    LevelConfig(
      level: 7,
      pipeSpeed: 200.0,
      gapSize: 140.0,
      gravity: 900.0,
      verticalMovement: true,
      oscillationSpeed: 1.0,
    ),
    
    // Level 8 - Fast + tight gap
    LevelConfig(
      level: 8,
      pipeSpeed: 220.0,
      gapSize: 130.0,
      gravity: 900.0,
      verticalMovement: true,
      oscillationSpeed: 1.2,
    ),
    
    // Level 9 - Vertical oscillation
    LevelConfig(
      level: 9,
      pipeSpeed: 240.0,
      gapSize: 120.0,
      gravity: 950.0,
      verticalMovement: true,
      oscillationSpeed: 1.5,
    ),
    
    // Level 10 - EXTREME MODE
    LevelConfig(
      level: 10,
      pipeSpeed: 280.0,
      gapSize: 110.0,
      gravity: 1000.0,
      verticalMovement: true,
      oscillationSpeed: 2.0,
    ),
  ];
  
  LevelConfig get currentConfig {
    final index = currentLevel - 1;
    if (index >= 0 && index < levels.length) {
      return levels[index];
    }
    // Return max level config if exceeded
    return levels.last;
  }
  
  void levelUp() {
    if (currentLevel < levels.length) {
      currentLevel++;
    }
  }
  
  void resetLevel() {
    currentLevel = 1;
  }
  
  String getLevelDescription() {
    switch (currentLevel) {
      case 1:
        return 'Easy Mode';
      case 2:
        return 'Faster Pipes';
      case 3:
        return 'Smaller Gap';
      case 4:
        return 'Speed Challenge';
      case 5:
        return 'Moving Pipes';
      case 6:
        return 'Heavy Bird';
      case 7:
        return 'Unpredictable';
      case 8:
        return 'Expert Mode';
      case 9:
        return 'Master Mode';
      case 10:
        return 'EXTREME!';
      default:
        return 'Level $currentLevel';
    }
  }
}
