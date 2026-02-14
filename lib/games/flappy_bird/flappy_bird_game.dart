import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'components/bird.dart';
import 'components/pipe.dart';
import 'components/background.dart';
import 'components/ground.dart';
import 'managers/level_manager.dart';
import 'managers/score_manager.dart';

enum GameState { start, playing, gameOver }

class FlappyBirdGame extends FlameGame with TapDetector, HasCollisionDetection {
  late Bird bird;
  late Background background;
  late Ground ground;
  late LevelManager levelManager;
  late ScoreManager scoreManager;
  
  GameState gameState = GameState.start;
  double pipeSpawnTimer = 0;
  double pipeSpawnInterval = 2.0; // seconds
  final List<Pipe> pipes = [];
  
  // Callbacks for UI updates
  Function(int)? onScoreUpdate;
  Function(int)? onLevelUpdate;
  Function()? onGameOver;
  Function()? onGameStart;
  
  // Make the game background transparent
  @override
  Color backgroundColor() => const Color(0x00000000); // Fully transparent
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Initialize managers
    levelManager = LevelManager();
    scoreManager = ScoreManager();
    await scoreManager.loadHighScore();
    
    // Add background
    background = Background();
    add(background);
    
    // Add ground
    ground = Ground();
    add(ground);
    
    // Add bird
    bird = Bird(position: Vector2(size.x * 0.2, size.y * 0.5));
    add(bird);
    
    // Initial state
    bird.freeze();
  }
  
  @override
  void update(double dt) {
    super.update(dt);
    
    if (gameState == GameState.playing) {
      // Spawn pipes
      pipeSpawnTimer += dt;
      if (pipeSpawnTimer >= pipeSpawnInterval) {
        pipeSpawnTimer = 0;
        _spawnPipe();
      }
      
      // Remove off-screen pipes and update score
      pipes.removeWhere((pipe) {
        if (pipe.position.x + pipe.width < 0) {
          pipe.removeFromParent();
          return true;
        }
        
        // Check if bird passed the pipe
        if (!pipe.scored && bird.position.x > pipe.position.x + pipe.width) {
          pipe.scored = true;
          _incrementScore();
        }
        
        return false;
      });
      
      // Check if bird is out of bounds
      if (bird.position.y > size.y - Ground.groundHeight || bird.position.y < 0) {
        _gameOver();
      }
    }
  }
  
  @override
  void onTapDown(TapDownInfo info) {
    super.onTapDown(info);
    
    if (gameState == GameState.start) {
      _startGame();
    } else if (gameState == GameState.playing) {
      bird.flap();
    }
  }
  
  void _startGame() {
    gameState = GameState.playing;
    bird.unfreeze();
    scoreManager.resetScore();
    levelManager.resetLevel();
    
    // Clear existing pipes
    for (var pipe in pipes) {
      pipe.removeFromParent();
    }
    pipes.clear();
    
    // Reset bird position
    bird.position = Vector2(size.x * 0.2, size.y * 0.5);
    bird.velocity = Vector2.zero();
    
    onGameStart?.call();
    onScoreUpdate?.call(0);
    onLevelUpdate?.call(1);
  }
  
  void _spawnPipe() {
    final config = levelManager.currentConfig;
    final pipe = Pipe(
      gameSize: size,
      pipeSpeed: config.pipeSpeed,
      gapSize: config.gapSize,
      verticalMovement: config.verticalMovement,
      oscillationSpeed: config.oscillationSpeed,
    );
    add(pipe);
    pipes.add(pipe);
  }
  
  void _incrementScore() {
    scoreManager.incrementScore();
    onScoreUpdate?.call(scoreManager.currentScore);
    
    // Check for level up (every 5 points)
    if (scoreManager.currentScore % 5 == 0 && scoreManager.currentScore > 0) {
      levelManager.levelUp();
      onLevelUpdate?.call(levelManager.currentLevel);
      
      // Update bird gravity if level requires it
      final config = levelManager.currentConfig;
      bird.updateGravity(config.gravity);
    }
  }
  
  void _gameOver() {
    gameState = GameState.gameOver;
    bird.freeze();
    
    scoreManager.updateHighScore();
    onGameOver?.call();
  }
  
  void reset() {
    gameState = GameState.start;
    bird.freeze();
    
    // Clear pipes
    for (var pipe in pipes) {
      pipe.removeFromParent();
    }
    pipes.clear();
    
    // Reset bird
    bird.position = Vector2(size.x * 0.2, size.y * 0.5);
    bird.velocity = Vector2.zero();
    
    pipeSpawnTimer = 0;
  }
  
  void onCollision() {
    if (gameState == GameState.playing) {
      _gameOver();
    }
  }
}
