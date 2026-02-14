import 'package:shared_preferences/shared_preferences.dart';

class ScoreManager {
  int currentScore = 0;
  int highScore = 0;
  
  static const String _highScoreKey = 'flappy_bird_high_score';
  
  Future<void> loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    highScore = prefs.getInt(_highScoreKey) ?? 0;
  }
  
  Future<void> saveHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_highScoreKey, highScore);
  }
  
  void incrementScore() {
    currentScore++;
  }
  
  void resetScore() {
    currentScore = 0;
  }
  
  void updateHighScore() {
    if (currentScore > highScore) {
      highScore = currentScore;
      saveHighScore();
    }
  }
}
