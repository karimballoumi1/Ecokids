import 'package:flutter/material.dart';
import 'package:flame/game.dart';
import 'flappy_bird_game.dart';
import 'screens/game_overlay.dart';
import 'components/video_background.dart';

class FlappyBirdPage extends StatefulWidget {
  const FlappyBirdPage({Key? key}) : super(key: key);

  @override
  State<FlappyBirdPage> createState() => _FlappyBirdPageState();
}

class _FlappyBirdPageState extends State<FlappyBirdPage> with SingleTickerProviderStateMixin {
  late FlappyBirdGame game;
  late AnimationController _animationController;
  late Animation<double> _pulseAnimation;
  int currentScore = 0;
  int currentLevel = 1;
  int highScore = 0;
  bool showStartScreen = true;
  bool showGameOverScreen = false;
  bool isGameLoaded = false;

  @override
  void initState() {
    super.initState();
    game = FlappyBirdGame();
    
    // Animation controller for pulsing effect
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    // Set up callbacks
    game.onScoreUpdate = (score) {
      setState(() {
        currentScore = score;
      });
    };
    
    game.onLevelUpdate = (level) {
      setState(() {
        currentLevel = level;
      });
    };
    
    game.onGameOver = () {
      setState(() {
        showGameOverScreen = true;
      });
    };
    
    game.onGameStart = () {
      setState(() {
        showStartScreen = false;
        showGameOverScreen = false;
        currentScore = 0;
        currentLevel = 1;
      });
    };
    
    // Load game and get high score
    _loadGame();
  }
  
  Future<void> _loadGame() async {
    // Wait for the game to fully load
    await Future.delayed(const Duration(milliseconds: 100));
    
    // Now scoreManager should be initialized
    if (mounted) {
      setState(() {
        highScore = game.scoreManager.highScore;
        isGameLoaded = true;
      });
    }
  }

  void _restartGame() {
    game.reset();
    setState(() {
      showStartScreen = true;
      showGameOverScreen = false;
      currentScore = 0;
      currentLevel = 1;
      highScore = game.scoreManager.highScore;
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Video background (bottom layer)
          const VideoBackground(),
          
          // Game canvas (semi-transparent background removed)
          GameWidget(game: game),
          
          // Game overlay (score, level)
          if (!showStartScreen && !showGameOverScreen)
            GameOverlay(
              score: currentScore,
              level: currentLevel,
              levelDescription: game.levelManager.getLevelDescription(),
            ),
          
          // Start screen
          if (showStartScreen)
            _buildStartScreen(),
          
          // Game over screen
          if (showGameOverScreen)
            _buildGameOverScreen(),
        ],
      ),
    );
  }

  Widget _buildStartScreen() {
    return GestureDetector(
      onTap: () {
        // Hide start screen and let the next tap start the game
        setState(() {
          showStartScreen = false;
        });
      },
      child: Container(
        color: Colors.black.withOpacity(0.5),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Title
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                decoration: BoxDecoration(
                  color: const Color(0xFFF39C12),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Text(
                  'FLAPPY BIRD',
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 2,
                    shadows: [
                      Shadow(
                        color: Colors.black,
                        offset: Offset(2, 2),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 50),
              
              // High score
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    const Text(
                      'HIGH SCORE',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$highScore',
                      style: const TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFF39C12),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 50),
              
              // Instructions
              Container(
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.symmetric(horizontal: 40),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.touch_app,
                      size: 50,
                      color: Color(0xFF3498DB),
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'TAP TO FLAP',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Avoid pipes and reach higher levels!\n+5 points = Level Up',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Color(0xFF7F8C8D),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 50),
              
              // Animated tap instruction
              ScaleTransition(
                scale: _pulseAnimation,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                  decoration: BoxDecoration(
                    color: const Color(0xFF27AE60),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF27AE60).withOpacity(0.5),
                        blurRadius: 15,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.touch_app, color: Colors.white, size: 30),
                      SizedBox(width: 15),
                      Text(
                        'TAP ANYWHERE TO START',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGameOverScreen() {
    // Update high score when showing game over screen
    highScore = game.scoreManager.highScore;
    final isNewHighScore = currentScore > highScore;
    
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 30),
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Game Over title
              const Text(
                'GAME OVER',
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFE74C3C),
                ),
              ),
              
              const SizedBox(height: 30),
              
              // New high score badge
              if (isNewHighScore)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF39C12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star, color: Colors.white),
                      SizedBox(width: 10),
                      Text(
                        'NEW HIGH SCORE!',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 10),
                      Icon(Icons.star, color: Colors.white),
                    ],
                  ),
                ),
              
              const SizedBox(height: 30),
              
              // Score display
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatCard('SCORE', currentScore, const Color(0xFF3498DB)),
                  _buildStatCard('BEST', highScore, const Color(0xFFF39C12)),
                ],
              ),
              
              const SizedBox(height: 20),
              
              // Level reached
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFFECF0F1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.emoji_events, color: Color(0xFF9B59B6), size: 30),
                    const SizedBox(width: 10),
                    Text(
                      'Level $currentLevel Reached',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  // Home button
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.home),
                    label: const Text('HOME'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF95A5A6),
                      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                  
                  // Restart button
                  ElevatedButton.icon(
                    onPressed: _restartGame,
                    icon: const Icon(Icons.refresh),
                    label: const Text('RESTART'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF27AE60),
                      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, int value, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '$value',
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
