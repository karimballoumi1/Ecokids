import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'package:provider/provider.dart';
import 'package:sqlite_flutter_crud/providers/language_provider.dart';
import 'package:sqlite_flutter_crud/providers/game_progress_provider.dart';
import 'package:sqlite_flutter_crud/JsonModels/picture_matching_levels.dart';

class PictureMatchingGamePage extends StatefulWidget {
  final int startLevel;
  
  const PictureMatchingGamePage({super.key, this.startLevel = 1});

  @override
  State<PictureMatchingGamePage> createState() => _PictureMatchingGamePageState();
}

class _PictureMatchingGamePageState extends State<PictureMatchingGamePage> 
    with TickerProviderStateMixin {
  int currentLevel = 1;
  int score = 0;
  bool isPlaying = false;
  Timer? gameTimer;
  int remainingSeconds = 0;
  List<PictureCard> cards = [];
  List<int> selectedCards = [];
  int matchedPairs = 0;
  bool showHint = false;
  int moves = 0;
  late AnimationController _flipController;
  late AnimationController _matchController;

  final List<PictureMatchingLevel> levels = PictureMatchingLevel.getLevels();

  @override
  void initState() {
    super.initState();
    currentLevel = widget.startLevel;
    
    _flipController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _matchController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    _flipController.dispose();
    _matchController.dispose();
    super.dispose();
  }

  void startLevel() {
    if (currentLevel > levels.length) {
      _showGameCompletedDialog();
      return;
    }

    final level = levels[currentLevel - 1];
    
    setState(() {
      isPlaying = true;
      remainingSeconds = level.timeLimit;
      selectedCards.clear();
      matchedPairs = 0;
      moves = 0;
      showHint = false;
      cards = _generateCards(level);
    });

    _startTimer();
  }

  List<PictureCard> _generateCards(PictureMatchingLevel level) {
    List<PictureCard> gameCards = [];
    
    // Create pairs of cards
    for (int i = 0; i < level.pairs; i++) {
      final imagePath = level.imagePaths[i % level.imagePaths.length];
      gameCards.add(PictureCard(id: i * 2, imagePath: imagePath, isFlipped: false, isMatched: false));
      gameCards.add(PictureCard(id: i * 2 + 1, imagePath: imagePath, isFlipped: false, isMatched: false));
    }
    
    // Shuffle cards
    gameCards.shuffle(Random());
    return gameCards;
  }

  void _startTimer() {
    gameTimer?.cancel();
    gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (remainingSeconds > 0) {
          remainingSeconds--;
        } else {
          _gameOver(false);
        }
      });
    });
  }

  void _selectCard(int index) {
    if (!isPlaying || 
        selectedCards.length >= 2 || 
        selectedCards.contains(index) || 
        cards[index].isMatched) {
      return;
    }

    setState(() {
      selectedCards.add(index);
      cards[index].isFlipped = true;
    });

    _flipController.forward().then((_) {
      _flipController.reverse();
    });

    if (selectedCards.length == 2) {
      setState(() {
        moves++;
      });
      _checkMatch();
    }
  }

  void _checkMatch() {
    final firstIndex = selectedCards[0];
    final secondIndex = selectedCards[1];
    
    // Check if the two cards form a pair (same pairId)
    final firstPairId = cards[firstIndex].id ~/ 2;
    final secondPairId = cards[secondIndex].id ~/ 2;
    
    if (firstPairId == secondPairId) {
      // Match found
      _matchController.forward().then((_) {
        setState(() {
          cards[firstIndex].isMatched = true;
          cards[secondIndex].isMatched = true;
          matchedPairs++;
          selectedCards.clear();
        });
        
        if (matchedPairs == levels[currentLevel - 1].pairs) {
          _gameOver(true);
        }
        
        _matchController.reverse();
      });
    } else {
      // No match
      Future.delayed(const Duration(milliseconds: 1000), () {
        setState(() {
          cards[firstIndex].isFlipped = false;
          cards[secondIndex].isFlipped = false;
          selectedCards.clear();
        });
      });
    }
  }

  void _useHint() {
    if (showHint) return;
    
    setState(() {
      showHint = true;
      remainingSeconds = (remainingSeconds - 15).clamp(0, remainingSeconds);
    });
    
    // Briefly show all unmatched cards
    for (int i = 0; i < cards.length; i++) {
      if (!cards[i].isMatched) {
        cards[i].isFlipped = true;
      }
    }
    
    setState(() {});
    
    Future.delayed(const Duration(milliseconds: 1500), () {
      setState(() {
        for (int i = 0; i < cards.length; i++) {
          if (!cards[i].isMatched && !selectedCards.contains(i)) {
            cards[i].isFlipped = false;
          }
        }
      });
    });
  }

  void _gameOver(bool won) {
    gameTimer?.cancel();
    setState(() {
      isPlaying = false;
    });

    if (won) {
      int timeBonus = remainingSeconds * 10;
      int movesPenalty = max(0, (moves - levels[currentLevel - 1].pairs * 2) * 5);
      int levelBonus = currentLevel * 100;
      int totalPoints = timeBonus + levelBonus - movesPenalty;
      
      setState(() {
        score += totalPoints;
      });

      _showLevelCompletedDialog(totalPoints);
    } else {
      _showLevelFailedDialog();
    }
  }

  void _showLevelCompletedDialog(int points) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final gameProgressProvider = Provider.of<GameProgressProvider>(context, listen: false);
    
    // Save progress
    gameProgressProvider.completePictureMatchingLevel(currentLevel, points);
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('🎉 ${languageProvider.translate('level_completed')}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${languageProvider.translate('theme')}: ${levels[currentLevel - 1].theme}', 
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text('${languageProvider.translate('points_earned')}: +$points'),
            Text('${languageProvider.translate('time_remaining')}: ${remainingSeconds}${languageProvider.translate('time_seconds')}'),
            Text('${languageProvider.translate('moves')}: $moves'),
            const SizedBox(height: 10),
            Text('${languageProvider.translate('total_score')}: $score', 
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.emoji_events, color: Colors.green.shade700, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Niveau ${currentLevel + 1} débloqué!',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.green.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                currentLevel++;
              });
              startLevel();
            },
            child: Text(currentLevel < levels.length ? languageProvider.translate('next_level') : languageProvider.translate('quit')),
          ),
        ],
      ),
    );
  }

  void _showLevelFailedDialog() {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('⏰ ${languageProvider.translate('time_up')}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${languageProvider.translate('theme')}: ${levels[currentLevel - 1].theme}', 
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text('${languageProvider.translate('pairs_found')}: $matchedPairs/${levels[currentLevel - 1].pairs}'),
            Text('${languageProvider.translate('current_score')}: $score'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(languageProvider.translate('quit')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              startLevel();
            },
            child: Text(languageProvider.translate('retry')),
          ),
        ],
      ),
    );
  }

  void _showGameCompletedDialog() {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('🏆 ${languageProvider.translate('game_completed')}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(languageProvider.translate('congratulations'), 
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(languageProvider.translate('all_levels_completed')),
            const SizedBox(height: 10),
            Text('${languageProvider.translate('final_score')}: $score', 
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(languageProvider.translate('quit')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                currentLevel = 1;
                score = 0;
              });
              startLevel();
            },
            child: Text(languageProvider.translate('restart')),
          ),
        ],
      ),
    );
  }

  Color _getTimerColor() {
    if (remainingSeconds > 30) return Colors.green;
    if (remainingSeconds > 15) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isRTL = languageProvider.currentLanguage == 'ar';
    
    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(languageProvider.translate('picture_matching_game')),
          backgroundColor: Colors.teal,
          actions: [
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  '${languageProvider.translate('score')}: $score',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.teal.shade100, Colors.white],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 20),
                _buildLevelInfo(languageProvider),
                const SizedBox(height: 20),
                if (isPlaying) ...[
                  _buildTimer(languageProvider),
                  const SizedBox(height: 20),
                  _buildGameStats(languageProvider),
                  const SizedBox(height: 20),
                  _buildCardGrid(),
                  const SizedBox(height: 20),
                  _buildActionButtons(languageProvider),
                ] else ...[
                  _buildStartScreen(languageProvider),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLevelInfo(LanguageProvider languageProvider) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildInfoItem(Icons.stars, languageProvider.translate('level'), '$currentLevel/20', Colors.teal),
            _buildInfoItem(Icons.category, languageProvider.translate('theme'), 
              isPlaying ? levels[currentLevel - 1].theme : '-', Colors.blue),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 30),
        const SizedBox(height: 5),
        Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
      ],
    );
  }

  Widget _buildTimer(LanguageProvider languageProvider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
      decoration: BoxDecoration(
        color: _getTimerColor().withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _getTimerColor(), width: 3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.timer, color: _getTimerColor(), size: 30),
          const SizedBox(width: 10),
          Text(
            '$remainingSeconds ${languageProvider.translate('time_seconds')}',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: _getTimerColor(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameStats(LanguageProvider languageProvider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatItem(
          Icons.check_circle, 
          languageProvider.translate('pairs_found'), 
          '$matchedPairs/${levels[currentLevel - 1].pairs}',
          Colors.green
        ),
        _buildStatItem(
          Icons.touch_app, 
          languageProvider.translate('moves'), 
          '$moves',
          Colors.orange
        ),
      ],
    );
  }

  Widget _buildStatItem(IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
              Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCardGrid() {
    final level = levels[currentLevel - 1];
    final screenWidth = MediaQuery.of(context).size.width;
    final gridWidth = screenWidth * 0.9;
    final cardWidth = (gridWidth - (level.gridCols - 1) * 10) / level.gridCols;
    final cardHeight = cardWidth * 0.8;
    
    return Expanded(
      child: Center(
        child: Container(
          width: gridWidth,
          height: cardHeight * level.gridRows + (level.gridRows - 1) * 10,
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: level.gridCols,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: cardWidth / cardHeight,
            ),
            itemCount: cards.length,
            itemBuilder: (context, index) {
              final card = cards[index];
              return GestureDetector(
                onTap: () => _selectCard(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: card.isMatched 
                          ? Colors.green.withOpacity(0.5)
                          : Colors.grey.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: card.isFlipped || card.isMatched
                      ? Container(
                          decoration: BoxDecoration(
                            color: card.isMatched ? Colors.green.shade100 : Colors.white,
                            border: Border.all(
                              color: card.isMatched ? Colors.green : Colors.teal,
                              width: 3,
                            ),
                          ),
                          child: Image.asset(
                            card.imagePath,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: _getFallbackColor(card.id ~/ 2),
                                child: Icon(
                                  _getIconForCard(card.id ~/ 2),
                                  size: cardWidth * 0.4,
                                  color: Colors.white,
                                ),
                              );
                            },
                          ),
                        )
                      : Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Colors.teal.shade400, Colors.teal.shade600],
                            ),
                            border: Border.all(color: Colors.teal.shade700, width: 2),
                          ),
                          child: Icon(
                            Icons.help_outline,
                            size: cardWidth * 0.3,
                            color: Colors.white,
                          ),
                        ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(LanguageProvider languageProvider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: isPlaying ? () {
                setState(() {
                  isPlaying = false;
                  gameTimer?.cancel();
                });
              } : null,
              icon: const Icon(Icons.pause),
              label: Text(languageProvider.translate('pause')),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: isPlaying && !showHint ? _useHint : null,
              icon: const Icon(Icons.lightbulb),
              label: Text(languageProvider.translate('hint_penalty')),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartScreen(LanguageProvider languageProvider) {
    return Expanded(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.photo_library, size: 100, color: Colors.teal.shade300),
            const SizedBox(height: 30),
            Text(
              '${languageProvider.translate('level')} $currentLevel',
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              languageProvider.translate('find_matching_pairs'),
              style: TextStyle(fontSize: 20, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.teal.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${languageProvider.translate('theme')}: ${levels[currentLevel - 1].theme}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.teal.shade50,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${languageProvider.translate('time')}: ${levels[currentLevel - 1].timeLimit}${languageProvider.translate('time_seconds')}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: startLevel,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.teal,
                padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                elevation: 8,
              ),
              child: Text(
                languageProvider.translate('start').toUpperCase(),
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                languageProvider.translate('find_all_matching_pairs'),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getFallbackColor(int pairId) {
    final colors = [
      Colors.red.shade400,
      Colors.blue.shade400,
      Colors.green.shade400,
      Colors.orange.shade400,
      Colors.purple.shade400,
      Colors.teal.shade400,
      Colors.pink.shade400,
      Colors.indigo.shade400,
      Colors.amber.shade400,
      Colors.cyan.shade400,
    ];
    return colors[pairId % colors.length];
  }

  IconData _getIconForCard(int pairId) {
    final icons = [
      Icons.pets,
      Icons.favorite,
      Icons.star,
      Icons.cake,
      Icons.music_note,
      Icons.sports_soccer,
      Icons.directions_car,
      Icons.home,
      Icons.local_florist,
      Icons.emoji_nature,
      Icons.wb_sunny,
      Icons.beach_access,
      Icons.flight,
      Icons.restaurant,
      Icons.school,
      Icons.work,
      Icons.fitness_center,
      Icons.palette,
      Icons.camera_alt,
      Icons.headphones,
    ];
    return icons[pairId % icons.length];
  }
}

class PictureCard {
  final int id;
  final String imagePath;
  bool isFlipped;
  bool isMatched;

  PictureCard({
    required this.id,
    required this.imagePath,
    required this.isFlipped,
    required this.isMatched,
  });
}
