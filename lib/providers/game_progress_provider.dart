import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../JsonModels/puzzle_level_model.dart';
import '../JsonModels/word_game_levels.dart';
import '../JsonModels/picture_matching_levels.dart';
import '../JsonModels/color_animal_levels.dart';

class GameProgressProvider extends ChangeNotifier {
  int _currentPuzzleLevel = 1;
  int _currentWordLevel = 1;
  int _currentPictureMatchingLevel = 1;
  int _currentColorAnimalLevel = 1;
  List<int> _completedPuzzleLevels = [];
  List<int> _completedWordLevels = [];
  List<int> _completedPictureMatchingLevels = [];
  List<int> _completedColorAnimalLevels = [];
  Map<int, int> _puzzleScores = {};
  Map<int, int> _wordScores = {};
  Map<int, int> _pictureMatchingScores = {};
  Map<int, int> _colorAnimalScores = {};

  // Getters
  int get currentPuzzleLevel => _currentPuzzleLevel;
  int get currentWordLevel => _currentWordLevel;
  int get currentPictureMatchingLevel => _currentPictureMatchingLevel;
  int get currentColorAnimalLevel => _currentColorAnimalLevel;
  List<int> get completedPuzzleLevels => _completedPuzzleLevels;
  List<int> get completedWordLevels => _completedWordLevels;
  List<int> get completedPictureMatchingLevels => _completedPictureMatchingLevels;
  List<int> get completedColorAnimalLevels => _completedColorAnimalLevels;
  Map<int, int> get puzzleScores => _puzzleScores;
  Map<int, int> get wordScores => _wordScores;
  Map<int, int> get pictureMatchingScores => _pictureMatchingScores;
  Map<int, int> get colorAnimalScores => _colorAnimalScores;

  // Initialize progress from shared preferences
  Future<void> loadProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _currentPuzzleLevel = prefs.getInt('current_puzzle_level') ?? 1;
      _currentWordLevel = prefs.getInt('current_word_level') ?? 1;
      _currentPictureMatchingLevel = prefs.getInt('current_picture_matching_level') ?? 1;
      _currentColorAnimalLevel = prefs.getInt('current_color_animal_level') ?? 1;
      
      final completedPuzzles = prefs.getStringList('completed_puzzle_levels');
      if (completedPuzzles != null) {
        _completedPuzzleLevels = completedPuzzles.map((e) => int.parse(e)).toList();
      }
      
      final completedWords = prefs.getStringList('completed_word_levels');
      if (completedWords != null) {
        _completedWordLevels = completedWords.map((e) => int.parse(e)).toList();
      }
      
      final completedPictureMatching = prefs.getStringList('completed_picture_matching_levels');
      if (completedPictureMatching != null) {
        _completedPictureMatchingLevels = completedPictureMatching.map((e) => int.parse(e)).toList();
      }

      final completedColorAnimals = prefs.getStringList('completed_color_animal_levels');
      if (completedColorAnimals != null) {
        _completedColorAnimalLevels = completedColorAnimals.map((e) => int.parse(e)).toList();
      }
      
      // Load scores
      final puzzleScoresStr = prefs.getString('puzzle_scores');
      if (puzzleScoresStr != null) {
        final Map<String, dynamic> scores = Map<String, dynamic>.from(
          // Simple parsing for demonstration
          puzzleScoresStr.split(',').where((s) => s.isNotEmpty).fold({}, (map, item) {
            final parts = item.split(':');
            if (parts.length == 2) {
              map[parts[0]] = int.tryParse(parts[1]) ?? 0;
            }
            return map;
          })
        );
        _puzzleScores = scores.map((key, value) => MapEntry(int.parse(key), value));
      }
      
      final wordScoresStr = prefs.getString('word_scores');
      if (wordScoresStr != null) {
        final Map<String, dynamic> scores = Map<String, dynamic>.from(
          wordScoresStr.split(',').where((s) => s.isNotEmpty).fold({}, (map, item) {
            final parts = item.split(':');
            if (parts.length == 2) {
              map[parts[0]] = int.tryParse(parts[1]) ?? 0;
            }
            return map;
          })
        );
        _wordScores = scores.map((key, value) => MapEntry(int.parse(key), value));
      }
      
      final pictureMatchingScoresStr = prefs.getString('picture_matching_scores');
      if (pictureMatchingScoresStr != null) {
        final Map<String, dynamic> scores = Map<String, dynamic>.from(
          pictureMatchingScoresStr.split(',').where((s) => s.isNotEmpty).fold({}, (map, item) {
            final parts = item.split(':');
            if (parts.length == 2) {
              map[parts[0]] = int.tryParse(parts[1]) ?? 0;
            }
            return map;
          })
        );
        _pictureMatchingScores = scores.map((key, value) => MapEntry(int.parse(key), value));
      }

      final colorAnimalScoresStr = prefs.getString('color_animal_scores');
      if (colorAnimalScoresStr != null) {
        final Map<String, dynamic> scores = Map<String, dynamic>.from(
          colorAnimalScoresStr.split(',').where((s) => s.isNotEmpty).fold({}, (map, item) {
            final parts = item.split(':');
            if (parts.length == 2) {
              map[parts[0]] = int.tryParse(parts[1]) ?? 0;
            }
            return map;
          })
        );
        _colorAnimalScores = scores.map((key, value) => MapEntry(int.parse(key), value));
      }
      
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error loading progress: $e');
    }
  }

  // Save progress to shared preferences
  Future<void> _saveProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('current_puzzle_level', _currentPuzzleLevel);
      await prefs.setInt('current_word_level', _currentWordLevel);
      await prefs.setInt('current_picture_matching_level', _currentPictureMatchingLevel);
      await prefs.setInt('current_color_animal_level', _currentColorAnimalLevel);
      await prefs.setStringList('completed_puzzle_levels', 
        _completedPuzzleLevels.map((e) => e.toString()).toList());
      await prefs.setStringList('completed_word_levels', 
        _completedWordLevels.map((e) => e.toString()).toList());
      await prefs.setStringList('completed_picture_matching_levels', 
        _completedPictureMatchingLevels.map((e) => e.toString()).toList());
      await prefs.setStringList('completed_color_animal_levels', 
        _completedColorAnimalLevels.map((e) => e.toString()).toList());
      
      // Save scores
      final puzzleScoresStr = _puzzleScores.entries
        .map((e) => '${e.key}:${e.value}')
        .join(',');
      await prefs.setString('puzzle_scores', puzzleScoresStr);
      
      final wordScoresStr = _wordScores.entries
        .map((e) => '${e.key}:${e.value}')
        .join(',');
      await prefs.setString('word_scores', wordScoresStr);
      
      final pictureMatchingScoresStr = _pictureMatchingScores.entries
        .map((e) => '${e.key}:${e.value}')
        .join(',');
      await prefs.setString('picture_matching_scores', pictureMatchingScoresStr);

      final colorAnimalScoresStr = _colorAnimalScores.entries
        .map((e) => '${e.key}:${e.value}')
        .join(',');
      await prefs.setString('color_animal_scores', colorAnimalScoresStr);
    } catch (e) {
      if (kDebugMode) print('Error saving progress: $e');
    }
  }

  // Complete puzzle level
  Future<void> completePuzzleLevel(int level, int score) async {
    if (!_completedPuzzleLevels.contains(level)) {
      _completedPuzzleLevels.add(level);
      _puzzleScores[level] = score;
      
      // Unlock next level
      if (level >= _currentPuzzleLevel) {
        _currentPuzzleLevel = level + 1;
      }
      
      await _saveProgress();
      notifyListeners();
    }
  }

  // Complete word level
  Future<void> completeWordLevel(int level, int score) async {
    if (!_completedWordLevels.contains(level)) {
      _completedWordLevels.add(level);
      _wordScores[level] = score;
      
      // Unlock next level
      if (level >= _currentWordLevel) {
        _currentWordLevel = level + 1;
      }
      
      await _saveProgress();
      notifyListeners();
    }
  }

  // Complete picture matching level
  Future<void> completePictureMatchingLevel(int level, int score) async {
    if (!_completedPictureMatchingLevels.contains(level)) {
      _completedPictureMatchingLevels.add(level);
      _pictureMatchingScores[level] = score;
      
      // Unlock next level
      if (level >= _currentPictureMatchingLevel) {
        _currentPictureMatchingLevel = level + 1;
      }
      
      await _saveProgress();
      notifyListeners();
    }
  }

  // Complete color animal level
  Future<void> completeColorAnimalLevel(int level, int score) async {
    if (!_completedColorAnimalLevels.contains(level)) {
      _completedColorAnimalLevels.add(level);
      _colorAnimalScores[level] = score;
      
      // Unlock next level
      if (level >= _currentColorAnimalLevel) {
        _currentColorAnimalLevel = level + 1;
      }
      
      await _saveProgress();
      notifyListeners();
    }
  }

  // Check if puzzle level is unlocked
  bool isPuzzleLevelUnlocked(int level) {
    return level <= _currentPuzzleLevel;
  }

  // Check if word level is unlocked
  bool isWordLevelUnlocked(int level) {
    return level <= _currentWordLevel;
  }

  // Check if picture matching level is unlocked
  bool isPictureMatchingLevelUnlocked(int level) {
    return level <= _currentPictureMatchingLevel;
  }

  // Check if color animal level is unlocked
  bool isColorAnimalLevelUnlocked(int level) {
    return level <= _currentColorAnimalLevel;
  }

  // Check if puzzle level is completed
  bool isPuzzleLevelCompleted(int level) {
    return _completedPuzzleLevels.contains(level);
  }

  // Check if word level is completed
  bool isWordLevelCompleted(int level) {
    return _completedWordLevels.contains(level);
  }

  // Check if picture matching level is completed
  bool isPictureMatchingLevelCompleted(int level) {
    return _completedPictureMatchingLevels.contains(level);
  }

  // Check if color animal level is completed
  bool isColorAnimalLevelCompleted(int level) {
    return _completedColorAnimalLevels.contains(level);
  }

  // Get puzzle level status
  PuzzleLevelStatus getPuzzleLevelStatus(int level) {
    if (isPuzzleLevelCompleted(level)) {
      return PuzzleLevelStatus.completed;
    } else if (isPuzzleLevelUnlocked(level)) {
      return PuzzleLevelStatus.unlocked;
    } else {
      return PuzzleLevelStatus.locked;
    }
  }

  // Get word level status
  WordLevelStatus getWordLevelStatus(int level) {
    if (isWordLevelCompleted(level)) {
      return WordLevelStatus.completed;
    } else if (isWordLevelUnlocked(level)) {
      return WordLevelStatus.unlocked;
    } else {
      return WordLevelStatus.locked;
    }
  }

  // Get picture matching level status
  PictureMatchingLevelStatus getPictureMatchingLevelStatus(int level) {
    if (isPictureMatchingLevelCompleted(level)) {
      return PictureMatchingLevelStatus.completed;
    } else if (isPictureMatchingLevelUnlocked(level)) {
      return PictureMatchingLevelStatus.unlocked;
    } else {
      return PictureMatchingLevelStatus.locked;
    }
  }

  // Get color animal level status
  ColorAnimalLevelStatus getColorAnimalLevelStatus(int level) {
    if (isColorAnimalLevelCompleted(level)) {
      return ColorAnimalLevelStatus.completed;
    } else if (isColorAnimalLevelUnlocked(level)) {
      return ColorAnimalLevelStatus.unlocked;
    } else {
      return ColorAnimalLevelStatus.locked;
    }
  }

  // Get progress percentage for puzzles
  double getPuzzleProgress() {
    final totalLevels = PuzzleLevels.getLevels().length;
    return _completedPuzzleLevels.length / totalLevels;
  }

  // Get progress percentage for words
  double getWordProgress() {
    final totalLevels = WordGameLevel.getLevels().length;
    return _completedWordLevels.length / totalLevels;
  }

  // Get progress percentage for picture matching
  double getPictureMatchingProgress() {
    final totalLevels = PictureMatchingLevel.getLevels().length;
    return _completedPictureMatchingLevels.length / totalLevels;
  }

  // Get progress percentage for color animal
  double getColorAnimalProgress() {
    final totalLevels = ColorAnimalLevel.getLevels().length;
    return _completedColorAnimalLevels.length / totalLevels;
  }

  // Reset all progress
  Future<void> resetProgress() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      _currentPuzzleLevel = 1;
      _currentWordLevel = 1;
      _currentPictureMatchingLevel = 1;
      _currentColorAnimalLevel = 1;
      _completedPuzzleLevels = [];
      _completedWordLevels = [];
      _completedPictureMatchingLevels = [];
      _completedColorAnimalLevels = [];
      _puzzleScores = {};
      _wordScores = {};
      _pictureMatchingScores = {};
      _colorAnimalScores = {};
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('Error resetting progress: $e');
    }
  }
}

enum PuzzleLevelStatus {
  locked,
  unlocked,
  completed,
}

enum WordLevelStatus {
  locked,
  unlocked,
  completed,
}

enum PictureMatchingLevelStatus {
  locked,
  unlocked,
  completed,
}

enum ColorAnimalLevelStatus {
  locked,
  unlocked,
  completed,
}
