import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';
import '../models/recyclable_object.dart';
import '../models/game_level.dart';
import '../data/objects_data.dart';
import '../data/levels_data.dart';
import 'dart:math';

class RecyclingGameProvider with ChangeNotifier {
  // Game state
  int _currentLevelNumber = 1;
  int _currentScore = 0;
  int _totalScore = 0;
  int _lives = 3;
  int _timeRemaining = 60;
  bool _isPlaying = false;
  bool _isPaused = false;
  Timer? _gameTimer;
  
  // Objects and bins
  List<RecyclableObject> _availableObjects = [];
  Map<RecyclingCategory, RecyclingBin> _recyclingBins = {};
  List<FallingObject> _fallingObjects = [];
  Timer? _spawnTimer;
  
  // Achievements
  int _perfectSorts = 0;
  int _combo = 0;
  int _maxCombo = 0;
  
  // Progress
  Map<int, LevelProgress> _levelProgress = {};
  
  // Getters
  int get currentLevelNumber => _currentLevelNumber;
  int get currentScore => _currentScore;
  int get totalScore => _totalScore;
  int get lives => _lives;
  int get timeRemaining => _timeRemaining;
  bool get isPlaying => _isPlaying;
  bool get isPaused => _isPaused;
  List<FallingObject> get fallingObjects => _fallingObjects;
  Map<RecyclingCategory, RecyclingBin> get recyclingBins => _recyclingBins;
  int get combo => _combo;
  int get maxCombo => _maxCombo;
  GameLevel? get currentLevel => _getCurrentLevel();
  
  RecyclingGameProvider() {
    _initialize();
  }
  
  Future<void> _initialize() async {
    _availableObjects = ObjectsData.getAllObjects();
    _recyclingBins = ObjectsData.getRecyclingBins();
    await _loadProgress();
  }
  
  GameLevel? _getCurrentLevel() {
    try {
      return LevelsData.getAllLevels().firstWhere(
        (level) => level.levelNumber == _currentLevelNumber,
      );
    } catch (e) {
      return null;
    }
  }
  
  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    _totalScore = prefs.getInt('recycling_total_score') ?? 0;
    _maxCombo = prefs.getInt('recycling_max_combo') ?? 0;
    
    // Load level progress
    for (int i = 1; i <= 20; i++) {
      final stars = prefs.getInt('recycling_level_${i}_stars') ?? 0;
      final highScore = prefs.getInt('recycling_level_${i}_highscore') ?? 0;
      _levelProgress[i] = LevelProgress(
        levelNumber: i,
        stars: stars,
        highScore: highScore,
        isUnlocked: i == 1 || (i > 1 && (_levelProgress[i - 1]?.stars ?? 0) > 0),
      );
    }
    notifyListeners();
  }
  
  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('recycling_total_score', _totalScore);
    await prefs.setInt('recycling_max_combo', _maxCombo);
    
    // Save level progress
    for (final entry in _levelProgress.entries) {
      await prefs.setInt('recycling_level_${entry.key}_stars', entry.value.stars);
      await prefs.setInt('recycling_level_${entry.key}_highscore', entry.value.highScore);
    }
  }
  
  void selectLevel(int levelNumber) {
    final level = LevelsData.getAllLevels().firstWhere(
      (l) => l.levelNumber == levelNumber,
    );
    
    if (_levelProgress[levelNumber]?.isUnlocked ?? false) {
      _currentLevelNumber = levelNumber;
      notifyListeners();
    }
  }
  
  void startLevel() {
    final level = _getCurrentLevel();
    if (level == null) return;
    
    _currentScore = 0;
    _lives = 3;
    _timeRemaining = level.timeLimit;
    _combo = 0;
    _perfectSorts = 0;
    _fallingObjects.clear();
    _isPlaying = true;
    _isPaused = false;
    
    // Start game timer
    _gameTimer?.cancel();
    _gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isPaused) {
        _timeRemaining--;
        if (_timeRemaining <= 0) {
          _endLevel();
        }
        notifyListeners();
      }
    });
    
    // Start spawning objects
    _startSpawning();
    notifyListeners();
  }
  
  void _startSpawning() {
    final level = _getCurrentLevel();
    if (level == null) return;
    
    _spawnTimer?.cancel();
    
    // Adjust spawn rate based on level speed
    final spawnInterval = (2000 / level.speed).round(); // milliseconds
    
    _spawnTimer = Timer.periodic(Duration(milliseconds: spawnInterval), (timer) {
      if (!_isPaused && _isPlaying) {
        _spawnObject();
      }
    });
  }
  
  void _spawnObject() {
    final level = _getCurrentLevel();
    if (level == null) return;
    
    // Get objects from level categories
    final levelObjects = _availableObjects.where(
      (obj) => level.categories.contains(obj.category),
    ).toList();
    
    if (levelObjects.isEmpty) return;
    
    final random = Random();
    final randomObject = levelObjects[random.nextInt(levelObjects.length)];
    
    // Random X position
    final randomX = random.nextDouble() * 0.8 + 0.1; // 10-90% of screen width
    
    final fallingObject = FallingObject(
      object: randomObject,
      xPosition: randomX,
      yPosition: 0.0,
      speed: level.speed,
    );
    
    _fallingObjects.add(fallingObject);
    notifyListeners();
  }
  
  void updateObjectPositions(double deltaTime) {
    if (!_isPlaying || _isPaused) return;
    
    final toRemove = <FallingObject>[];
    
    for (final obj in _fallingObjects) {
      obj.yPosition += obj.speed * deltaTime * 0.3;
      
      // Object fell off screen - lose a life
      if (obj.yPosition > 1.0) {
        toRemove.add(obj);
        _loseLife();
      }
    }
    
    _fallingObjects.removeWhere((obj) => toRemove.contains(obj));
    notifyListeners();
  }
  
  void sortObject(FallingObject fallingObject, RecyclingCategory selectedBin) {
    if (!_isPlaying || _isPaused) return;
    
    final isCorrect = fallingObject.object.category == selectedBin;
    
    if (isCorrect) {
      // Correct sort
      _currentScore += fallingObject.object.points;
      _totalScore += fallingObject.object.points;
      _combo++;
      _perfectSorts++;
      
      if (_combo > _maxCombo) {
        _maxCombo = _combo;
      }
      
      // Bonus points for combo
      if (_combo > 1) {
        final comboBonus = (_combo - 1) * 5;
        _currentScore += comboBonus;
        _totalScore += comboBonus;
      }
    } else {
      // Wrong sort
      _loseLife();
      _combo = 0;
    }
    
    _fallingObjects.remove(fallingObject);
    notifyListeners();
  }
  
  void _loseLife() {
    _lives--;
    _combo = 0;
    
    if (_lives <= 0) {
      _endLevel();
    }
    notifyListeners();
  }
  
  void pauseGame() {
    _isPaused = true;
    notifyListeners();
  }
  
  void resumeGame() {
    _isPaused = false;
    notifyListeners();
  }
  
  void _endLevel() {
    _isPlaying = false;
    _gameTimer?.cancel();
    _spawnTimer?.cancel();
    _fallingObjects.clear();
    
    final level = _getCurrentLevel();
    if (level == null) return;
    
    // Calculate stars (1-3)
    int stars = 0;
    if (_currentScore >= level.targetScore * 0.5) stars = 1;
    if (_currentScore >= level.targetScore * 0.75) stars = 2;
    if (_currentScore >= level.targetScore) stars = 3;
    
    // Update progress
    final currentProgress = _levelProgress[_currentLevelNumber] ?? LevelProgress(
      levelNumber: _currentLevelNumber,
      stars: 0,
      highScore: 0,
      isUnlocked: true,
    );
    
    if (stars > currentProgress.stars) {
      currentProgress.stars = stars;
    }
    
    if (_currentScore > currentProgress.highScore) {
      currentProgress.highScore = _currentScore;
    }
    
    _levelProgress[_currentLevelNumber] = currentProgress;
    
    // Unlock next level if got at least 1 star
    if (stars > 0 && _currentLevelNumber < 20) {
      final nextLevel = _levelProgress[_currentLevelNumber + 1] ?? LevelProgress(
        levelNumber: _currentLevelNumber + 1,
        stars: 0,
        highScore: 0,
        isUnlocked: false,
      );
      nextLevel.isUnlocked = true;
      _levelProgress[_currentLevelNumber + 1] = nextLevel;
    }
    
    _saveProgress();
    notifyListeners();
  }
  
  void quitLevel() {
    _isPlaying = false;
    _gameTimer?.cancel();
    _spawnTimer?.cancel();
    _fallingObjects.clear();
    notifyListeners();
  }
  
  LevelProgress? getLevelProgress(int levelNumber) {
    return _levelProgress[levelNumber];
  }
  
  @override
  void dispose() {
    _gameTimer?.cancel();
    _spawnTimer?.cancel();
    super.dispose();
  }
}

class FallingObject {
  final RecyclableObject object;
  double xPosition; // 0.0 to 1.0 (percentage of screen width)
  double yPosition; // 0.0 to 1.0 (percentage of screen height)
  final double speed;
  
  FallingObject({
    required this.object,
    required this.xPosition,
    required this.yPosition,
    required this.speed,
  });
}

class LevelProgress {
  final int levelNumber;
  int stars;
  int highScore;
  bool isUnlocked;
  
  LevelProgress({
    required this.levelNumber,
    required this.stars,
    required this.highScore,
    required this.isUnlocked,
  });
}
