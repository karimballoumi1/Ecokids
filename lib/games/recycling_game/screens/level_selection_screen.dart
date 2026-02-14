import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/recycling_game_provider.dart';
import '../data/levels_data.dart';
import '../models/game_level.dart';
import 'recycling_game_screen.dart';
import 'package:sqlite_flutter_crud/providers/language_provider.dart';

class LevelSelectionScreen extends StatelessWidget {
  const LevelSelectionScreen({Key? key}) : super(key: key);

  Color _getDifficultyColor(LevelDifficulty difficulty) {
    switch (difficulty) {
      case LevelDifficulty.easy:
        return Colors.green;
      case LevelDifficulty.medium:
        return Colors.orange;
      case LevelDifficulty.hard:
        return Colors.red;
      case LevelDifficulty.expert:
        return Colors.purple;
    }
  }

  String _getDifficultyText(LevelDifficulty difficulty) {
    switch (difficulty) {
      case LevelDifficulty.easy:
        return 'EASY';
      case LevelDifficulty.medium:
        return 'MEDIUM';
      case LevelDifficulty.hard:
        return 'HARD';
      case LevelDifficulty.expert:
        return 'EXPERT';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.green.shade400,
              Colors.blue.shade400,
              Colors.purple.shade400,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(context),
              Expanded(
                child: _buildLevelGrid(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Consumer2<RecyclingGameProvider, LanguageProvider>(
      builder: (context, provider, languageProvider, child) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.95),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                    iconSize: 28,
                  ),
                  Expanded(
                    child: Text(
                      languageProvider.translate('recycling_game'),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 16),
              
              // Stats
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatCard(
                    Icons.stars,
                    languageProvider.translate('total_score'),
                    '${provider.totalScore}',
                    Colors.amber,
                  ),
                  _buildStatCard(
                    Icons.local_fire_department,
                    languageProvider.translate('max_combo'),
                    '${provider.maxCombo}x',
                    Colors.orange,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLevelGrid(BuildContext context) {
    final levels = LevelsData.getAllLevels();
    
    return Consumer<RecyclingGameProvider>(
      builder: (context, provider, child) {
        return GridView.builder(
          padding: const EdgeInsets.all(20),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.9,
          ),
          itemCount: levels.length,
          itemBuilder: (context, index) {
            final level = levels[index];
            final progress = provider.getLevelProgress(level.levelNumber);
            final isUnlocked = progress?.isUnlocked ?? false;
            
            return _buildLevelCard(context, level, progress, isUnlocked, provider);
          },
        );
      },
    );
  }

  Widget _buildLevelCard(
    BuildContext context,
    GameLevel level,
    LevelProgress? progress,
    bool isUnlocked,
    RecyclingGameProvider provider,
  ) {
    return GestureDetector(
      onTap: isUnlocked
          ? () {
              provider.selectLevel(level.levelNumber);
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ChangeNotifierProvider.value(
                    value: provider,
                    child: const RecyclingGameScreen(),
                  ),
                ),
              );
            }
          : null,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: isUnlocked
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        _getDifficultyColor(level.difficulty).withOpacity(0.8),
                        _getDifficultyColor(level.difficulty),
                      ],
                    )
                  : LinearGradient(
                      colors: [
                        Colors.grey.shade500,
                        Colors.grey.shade700,
                      ],
                    ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Stack(
                children: [
                  // Locked overlay
                  if (!isUnlocked)
                    Container(
                      color: Colors.black.withOpacity(0.5),
                      child: const Center(
                        child: Icon(
                          Icons.lock,
                          size: 48,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  
                  // Level content
                  if (isUnlocked)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Level number
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${level.levelNumber}',
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 4),
                          
                          // Stars
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              3,
                              (index) => Icon(
                                index < (progress?.stars ?? 0)
                                    ? Icons.star
                                    : Icons.star_border,
                                color: Colors.amber,
                                size: 20,
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 4),
                          
                          // High score
                          if ((progress?.highScore ?? 0) > 0)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${progress!.highScore}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            )
                          else
                            const SizedBox(height: 18),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          
          // Play button overlay
          if (isUnlocked)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
