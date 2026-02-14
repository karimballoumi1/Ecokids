import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'package:provider/provider.dart';
import 'package:sqlite_flutter_crud/providers/language_provider.dart';
import 'package:sqlite_flutter_crud/providers/game_progress_provider.dart';
import 'package:sqlite_flutter_crud/JsonModels/word_game_levels.dart';

class FindWordGamePage extends StatefulWidget {
  final int startLevel;
  
  const FindWordGamePage({super.key, this.startLevel = 1});

  @override
  State<FindWordGamePage> createState() => _FindWordGamePageState();
}

class _FindWordGamePageState extends State<FindWordGamePage> {
  int currentLevel = 1;
  int score = 0;
  bool isPlaying = false;
  Timer? gameTimer;
  int remainingSeconds = 0;
  String targetWord = '';
  List<String> displayedLetters = [];
  List<int> selectedIndices = [];
  String currentWord = '';
  bool showHint = false;
  String currentHint = '';

  final List<WordGameLevel> levels = WordGameLevel.getLevels();

  @override
  void initState() {
    super.initState();
    currentLevel = widget.startLevel;
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }

  void startLevel() {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    
    if (currentLevel > levels.length) {
      _showGameCompletedDialog();
      return;
    }

    final level = levels[currentLevel - 1];
    
    setState(() {
      isPlaying = true;
      targetWord = level.getWord(languageProvider.currentLanguage);
      currentHint = level.getHint(languageProvider.currentLanguage);
      remainingSeconds = level.time;
      selectedIndices.clear();
      currentWord = '';
      showHint = false;
      displayedLetters = _shuffleLetters(targetWord);
    });

    _startTimer();
  }

  List<String> _shuffleLetters(String word) {
    List<String> letters = word.split('');
    final extraLetters = _getExtraLetters();
    final random = Random();
    int extraCount = (currentLevel / 5).floor() + 2;
    
    for (int i = 0; i < extraCount; i++) {
      letters.add(extraLetters[random.nextInt(extraLetters.length)]);
    }
    
    letters.shuffle();
    return letters;
  }

  String _getExtraLetters() {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    switch (languageProvider.currentLanguage) {
      case 'ar':
        return 'ابتثجحخدذرزسشصضطظعغفقكلمنهوي';
      case 'en':
        return 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
      case 'fr':
      default:
        return 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
    }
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

  void _selectLetter(int index) {
    if (!isPlaying || selectedIndices.contains(index)) return;

    setState(() {
      selectedIndices.add(index);
      currentWord += displayedLetters[index];
    });

    if (currentWord.length == targetWord.length) {
      _checkWord();
    }
  }

  void _checkWord() {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    
    if (currentWord == targetWord) {
      _gameOver(true);
    } else {
      setState(() {
        selectedIndices.clear();
        currentWord = '';
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(languageProvider.translate('incorrect_word')),
          duration: const Duration(seconds: 1),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _clearSelection() {
    setState(() {
      selectedIndices.clear();
      currentWord = '';
    });
  }

  void _useHint() {
    setState(() {
      showHint = true;
      remainingSeconds = (remainingSeconds - 10).clamp(0, remainingSeconds);
    });
  }

  void _gameOver(bool won) {
    gameTimer?.cancel();
    setState(() {
      isPlaying = false;
    });

    if (won) {
      int timeBonus = remainingSeconds * 10;
      int levelBonus = currentLevel * 50;
      int totalPoints = timeBonus + levelBonus;
      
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
    gameProgressProvider.completeWordLevel(currentLevel, points);
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('🎉 ${languageProvider.translate('level_completed')}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${languageProvider.translate('word_found')}: $targetWord', 
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text('${languageProvider.translate('points_earned')}: +$points'),
            Text('${languageProvider.translate('time_remaining')}: ${remainingSeconds}${languageProvider.translate('time_seconds')}'),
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
                    'Niveau ${currentLevel} débloqué!',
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
            Text('${languageProvider.translate('word_was')}: $targetWord', 
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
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
    if (remainingSeconds > 20) return Colors.green;
    if (remainingSeconds > 10) return Colors.orange;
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
          title: Text(languageProvider.translate('find_word_game')),
          backgroundColor: Colors.deepPurple,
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
              colors: [Colors.deepPurple.shade100, Colors.white],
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
                  _buildCurrentWord(languageProvider),
                  const SizedBox(height: 30),
                  _buildLetterGrid(),
                  const SizedBox(height: 20),
                  _buildActionButtons(languageProvider),
                  if (showHint) _buildHintDisplay(languageProvider),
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
            _buildInfoItem(Icons.stars, languageProvider.translate('level'), '$currentLevel/30', Colors.deepPurple),
            _buildInfoItem(Icons.text_fields, languageProvider.translate('letters'), 
              isPlaying ? '${targetWord.length}' : '-', Colors.blue),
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
        Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
      ],
    );
  }

  Widget _buildTimer(LanguageProvider languageProvider) {
    final timerColor = _getTimerColor();
    final isCritical = remainingSeconds <= 10;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            timerColor.withOpacity(0.9),
            timerColor.withOpacity(0.7),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: timerColor.withOpacity(0.4),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icône de sablier animé
          TweenAnimationBuilder(
            duration: const Duration(seconds: 1),
            tween: Tween(begin: 0.0, end: 1.0),
            builder: (context, value, child) {
              return Transform.rotate(
                angle: value * 6.28, // 360 degrés en radians
                child: child,
              );
            },
            child: Icon(
              isCritical ? Icons.hourglass_bottom : Icons.hourglass_top,
              color: Colors.white,
              size: 28,
            ),
          ),
          
          const SizedBox(width: 12),
          
          // Compte à rebours
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            transitionBuilder: (Widget child, Animation<double> animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, -0.5),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: Text(
              '$remainingSeconds ${languageProvider.translate('time_seconds')}',
              key: ValueKey<int>(remainingSeconds),
              style: TextStyle(
                fontSize: isCritical ? 34 : 30,
                fontWeight: isCritical ? FontWeight.w900 : FontWeight.bold,
                color: Colors.white,
                letterSpacing: isCritical ? 1.5 : 1.0,
                shadows: [
                  Shadow(
                    offset: const Offset(0, 1),
                    blurRadius: 3,
                    color: Colors.black.withOpacity(0.3),
                  ),
                ],
              ),
            ),
          ),
          
          // Effet de pulsation pour les 10 dernières secondes
          if (isCritical) ...[
            const SizedBox(width: 10),
            TweenAnimationBuilder(
              tween: Tween<double>(begin: 1.0, end: 1.5),
              duration: const Duration(milliseconds: 500),
              builder: (context, value, child) {
                return Transform.scale(
                  scale: value,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.red.withOpacity(0.8),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCurrentWord(LanguageProvider languageProvider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      margin: const EdgeInsets.symmetric(horizontal: 30),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.white, Colors.grey.shade50],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.deepPurple.withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurple.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 8),
            spreadRadius: 2,
          ),
        ],
      ),
      child: Center(
        child: currentWord.isEmpty
            ? Text(
                languageProvider.translate('select_letters'),
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey.shade500,
                  fontStyle: FontStyle.italic,
                  letterSpacing: 1.2,
                ),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: currentWord.split('').asMap().entries.map((entry) {
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.deepPurple.shade400,
                          Colors.deepPurple.shade600,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.deepPurple.withOpacity(0.3),
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Text(
                      entry.value,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1.5,
                        shadows: [
                          Shadow(
                            offset: Offset(0, 1),
                            blurRadius: 2,
                            color: Colors.black26,
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
      ),
    );
  }

  Widget _buildLetterGrid() {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.deepPurple.withOpacity(0.1),
              blurRadius: 15,
              spreadRadius: 5,
            ),
          ],
        ),
        child: GridView.builder(
          padding: const EdgeInsets.all(10),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1,
          ),
          itemCount: displayedLetters.length,
          itemBuilder: (context, index) {
            bool isSelected = selectedIndices.contains(index);
            return AnimatedScale(
              scale: isSelected ? 0.95 : 1.0,
              duration: const Duration(milliseconds: 150),
              child: GestureDetector(
                onTap: () => _selectLetter(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    gradient: isSelected 
                        ? LinearGradient(
                            colors: [
                              Colors.deepPurple.shade600, 
                              Colors.deepPurple.shade400
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : LinearGradient(
                            colors: [Colors.white, Colors.grey.shade100],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: isSelected 
                          ? Colors.deepPurple.shade700 
                          : Colors.grey.shade300,
                      width: isSelected ? 2 : 1.5,
                    ),
                    boxShadow: [
                      if (isSelected)
                        BoxShadow(
                          color: Colors.deepPurple.withOpacity(0.4),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        )
                      else
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.2),
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                    ],
                  ),
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : Colors.deepPurple,
                        shadows: isSelected
                            ? [
                                Shadow(
                                  offset: const Offset(0, 2),
                                  blurRadius: 3,
                                  color: Colors.black.withOpacity(0.3),
                                ),
                              ]
                            : null,
                      ),
                      child: Text(
                        displayedLetters[index],
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildActionButtons(LanguageProvider languageProvider) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurple.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Bouton Effacer
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.orange.shade400, Colors.orange.shade600],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _clearSelection,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.clear, size: 22),
                    const SizedBox(width: 8),
                    Text(
                      languageProvider.translate('clear').toUpperCase(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Bouton Indice
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 5),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue.shade400, Colors.blue.shade600],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: _useHint,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.lightbulb_outline, size: 22),
                    const SizedBox(width: 8),
                    Text(
                      languageProvider.translate('hint').toUpperCase(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHintDisplay(LanguageProvider languageProvider) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.amber.shade100,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.amber, width: 2),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb, color: Colors.amber),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              currentHint,
              style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartScreen(LanguageProvider languageProvider) {
    return Expanded(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Carte de niveau avec effet 3D
              Transform.rotate(
                angle: -0.03,
                child: Container(
                  width: 280,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.deepPurple.shade400, Colors.deepPurple.shade700],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.deepPurple.withOpacity(0.6),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.auto_awesome,
                        size: 50,
                        color: Colors.amber,
                      ),
                      const SizedBox(height: 15),
                      Text(
                        '${languageProvider.translate('level')} $currentLevel',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 2,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        languageProvider.translate('find_the_hidden_word'),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.white70,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 50),
              
              // Bouton de démarrage avec effet de profondeur
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.4),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: startLevel,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Colors.white24,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.play_arrow, size: 26),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        languageProvider.translate('start_game').toUpperCase(),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Indicateur de difficulté
              if (currentLevel <= 10)
                _buildDifficultyIndicator(languageProvider, 'easy', 0.3)
              else if (currentLevel <= 20)
                _buildDifficultyIndicator(languageProvider, 'medium', 0.6)
              else
                _buildDifficultyIndicator(languageProvider, 'hard', 1.0),
              
              const SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  languageProvider.translate('select_letters_order'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.grey),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildDifficultyIndicator(LanguageProvider languageProvider, String difficulty, double value) {
    Color color;
    switch (difficulty) {
      case 'easy':
        color = Colors.green;
        break;
      case 'medium':
        color = Colors.orange;
        break;
      case 'hard':
      default:
        color = Colors.red;
    }
    
    return Column(
      children: [
        Text(
          '${languageProvider.translate('difficulty')}: ${languageProvider.translate(difficulty)}',
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          width: 200,
          height: 8,
          decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 800),
                width: 200 * value,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withOpacity(0.7)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
