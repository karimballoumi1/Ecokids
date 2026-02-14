import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recycling_game_provider.dart';
import '../models/recyclable_object.dart';
import 'dart:math' as math;

class RecyclingGameScreen extends StatefulWidget {
  const RecyclingGameScreen({Key? key}) : super(key: key);

  @override
  State<RecyclingGameScreen> createState() => _RecyclingGameScreenState();
}

class _RecyclingGameScreenState extends State<RecyclingGameScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 16),
    )..addListener(() {
        final provider = context.read<RecyclingGameProvider>();
        provider.updateObjectPositions(0.016); // ~60 FPS
      });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _startGame() {
    final provider = context.read<RecyclingGameProvider>();
    provider.startLevel();
    _animationController.repeat();
  }

  void _pauseGame() {
    final provider = context.read<RecyclingGameProvider>();
    provider.pauseGame();
    _animationController.stop();
  }

  void _resumeGame() {
    final provider = context.read<RecyclingGameProvider>();
    provider.resumeGame();
    _animationController.repeat();
  }

  void _quitGame() {
    final provider = context.read<RecyclingGameProvider>();
    provider.quitLevel();
    _animationController.stop();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.lightBlue.shade300,
              Colors.green.shade200,
            ],
          ),
        ),
        child: SafeArea(
          child: Consumer<RecyclingGameProvider>(
            builder: (context, provider, child) {
              if (!provider.isPlaying) {
                return _buildStartScreen(provider);
              }

              return Stack(
                children: [
                  // Game area
                  Column(
                    children: [
                      _buildHeader(provider),
                      Expanded(
                        child: _buildGameArea(provider),
                      ),
                      _buildRecyclingBins(provider),
                    ],
                  ),
                  
                  // Pause overlay
                  if (provider.isPaused) _buildPauseOverlay(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStartScreen(RecyclingGameProvider provider) {
    final level = provider.currentLevel;
    if (level == null) return const SizedBox();

    return Center(
      child: Container(
        margin: const EdgeInsets.all(24),
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Level badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green.shade400, Colors.blue.shade400],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'LEVEL ${level.levelNumber}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Title
            Text(
              level.title,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade800,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              level.titleAr,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            
            // Description
            Text(
              level.description,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            
            // Level stats
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _buildStatRow(Icons.timer, 'Time Limit', '${level.timeLimit}s'),
                  const SizedBox(height: 12),
                  _buildStatRow(Icons.star, 'Target Score', '${level.targetScore}'),
                  const SizedBox(height: 12),
                  _buildStatRow(Icons.speed, 'Speed', '${level.speed.toStringAsFixed(1)}x'),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            // Start button
            ElevatedButton(
              onPressed: _startGame,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade500,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                elevation: 8,
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.play_arrow, size: 32),
                  SizedBox(width: 8),
                  Text(
                    'START',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Back button
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'BACK TO LEVELS',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.green.shade600, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            color: Colors.grey.shade900,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(RecyclingGameProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Level and score
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Level ${provider.currentLevelNumber}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Score: ${provider.currentScore}',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade700,
                    ),
                  ),
                ],
              ),
              
              // Timer
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: provider.timeRemaining <= 10
                      ? Colors.red.shade100
                      : Colors.blue.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.timer,
                      color: provider.timeRemaining <= 10
                          ? Colors.red.shade700
                          : Colors.blue.shade700,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${provider.timeRemaining}s',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: provider.timeRemaining <= 10
                            ? Colors.red.shade700
                            : Colors.blue.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Pause button
              IconButton(
                onPressed: _pauseGame,
                icon: const Icon(Icons.pause),
                iconSize: 32,
                color: Colors.grey.shade700,
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Lives and combo
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Lives
              Row(
                children: List.generate(
                  3,
                  (index) => Icon(
                    index < provider.lives ? Icons.favorite : Icons.favorite_border,
                    color: Colors.red,
                    size: 28,
                  ),
                ),
              ),
              
              // Combo
              if (provider.combo > 1)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.orange.shade500, Colors.red.shade500],
                    ),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    '🔥 ${provider.combo}x COMBO',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGameArea(RecyclingGameProvider provider) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: provider.fallingObjects.map((fallingObj) {
            return Positioned(
              left: fallingObj.xPosition * constraints.maxWidth - 40,
              top: fallingObj.yPosition * constraints.maxHeight - 40,
              child: _buildFallingObject(fallingObj),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildFallingObject(FallingObject fallingObj) {
    return Draggable<FallingObject>(
      data: fallingObj,
      feedback: Material(
        color: Colors.transparent,
        child: Transform.scale(
          scale: 1.2,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: fallingObj.object.color.withOpacity(0.9),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Center(
              child: Text(
                fallingObj.object.icon,
                style: const TextStyle(fontSize: 48),
              ),
            ),
          ),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: fallingObj.object.color.withOpacity(0.3),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Text(
              fallingObj.object.icon,
              style: const TextStyle(fontSize: 48),
            ),
          ),
        ),
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.8, end: 1.0),
        duration: const Duration(milliseconds: 300),
        builder: (context, scale, child) {
          return Transform.scale(
            scale: scale,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: fallingObj.object.color.withOpacity(0.9),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  fallingObj.object.icon,
                  style: const TextStyle(fontSize: 48),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecyclingBins(RecyclingGameProvider provider) {
    final level = provider.currentLevel;
    if (level == null) return const SizedBox();

    final bins = level.categories
        .map((cat) => provider.recyclingBins[cat])
        .where((bin) => bin != null)
        .toList();

    return Container(
      height: 120,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
          ),
        ],
      ),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: bins.length,
        itemBuilder: (context, index) {
          final bin = bins[index]!;
          return _buildRecyclingBin(bin, provider);
        },
      ),
    );
  }

  Widget _buildRecyclingBin(RecyclingBin bin, RecyclingGameProvider provider) {
    return DragTarget<FallingObject>(
      onAccept: (fallingObject) {
        provider.sortObject(fallingObject, bin.category);
      },
      builder: (context, candidateData, rejectedData) {
        final isHovered = candidateData.isNotEmpty;
        
        return Container(
          width: 90,
          margin: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: isHovered
                ? bin.color.withOpacity(0.5)
                : bin.color.withOpacity(0.3),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: bin.color,
              width: isHovered ? 4 : 2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                bin.icon,
                size: 40,
                color: bin.color.withOpacity(0.8),
              ),
              const SizedBox(height: 4),
              Text(
                bin.name.split(' ')[0],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildPauseOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(32),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'PAUSED',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _resumeGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.play_arrow),
                    SizedBox(width: 8),
                    Text('RESUME', style: TextStyle(fontSize: 18)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: _quitGame,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                ),
                child: const Text('QUIT', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
