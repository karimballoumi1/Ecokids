import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:async';
import 'package:provider/provider.dart';
import 'package:sqlite_flutter_crud/providers/language_provider.dart';
import 'package:sqlite_flutter_crud/providers/game_progress_provider.dart';
import 'package:sqlite_flutter_crud/JsonModels/puzzle_level_model.dart';

class NetworkImagePuzzlePage extends StatefulWidget {
  final int level;
  final String title;
  final String imageUrl;
  final int gridSize;

  const NetworkImagePuzzlePage({
    super.key,
    required this.level,
    required this.title,
    required this.imageUrl,
    required this.gridSize,
  });

  @override
  State<NetworkImagePuzzlePage> createState() => _NetworkImagePuzzlePageState();
}

class _NetworkImagePuzzlePageState extends State<NetworkImagePuzzlePage> {
  late List<int> tiles;
  late int emptyTileIndex;
  int moves = 0;
  bool isCompleted = false;
  bool showNumbers = false;
  Timer? _timer;
  int _secondsRemaining = 40;

  @override
  void initState() {
    super.initState();
    _initializePuzzle();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _secondsRemaining = 40;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0 && !isCompleted) {
        setState(() {
          _secondsRemaining--;
        });
      } else if (_secondsRemaining == 0 && !isCompleted) {
        _timer?.cancel();
        _showTimeExpiredDialog();
      }
    });
  }

  void _initializePuzzle() {
    final totalTiles = widget.gridSize * widget.gridSize;
    tiles = List.generate(totalTiles, (index) => index);
    emptyTileIndex = totalTiles - 1;
    
    // Shuffle the puzzle
    _shufflePuzzle();
  }

  void _shufflePuzzle() {
    final random = Random();
    // Perform random valid moves to ensure solvability
    for (int i = 0; i < widget.gridSize * widget.gridSize * 10; i++) {
      final validMoves = _getValidMoves();
      if (validMoves.isNotEmpty) {
        final randomMove = validMoves[random.nextInt(validMoves.length)];
        _moveTile(randomMove, countMove: false);
      }
    }
    setState(() {
      moves = 0;
    });
  }

  List<int> _getValidMoves() {
    final validMoves = <int>[];
    final row = emptyTileIndex ~/ widget.gridSize;
    final col = emptyTileIndex % widget.gridSize;

    if (row > 0) validMoves.add(emptyTileIndex - widget.gridSize);
    if (row < widget.gridSize - 1) validMoves.add(emptyTileIndex + widget.gridSize);
    if (col > 0) validMoves.add(emptyTileIndex - 1);
    if (col < widget.gridSize - 1) validMoves.add(emptyTileIndex + 1);

    return validMoves;
  }

  void _moveTile(int tileIndex, {bool countMove = true}) {
    if (_getValidMoves().contains(tileIndex)) {
      setState(() {
        tiles[emptyTileIndex] = tiles[tileIndex];
        tiles[tileIndex] = widget.gridSize * widget.gridSize - 1;
        emptyTileIndex = tileIndex;
        if (countMove) {
          moves++;
          _checkCompletion();
        }
      });
    }
  }

  void _checkCompletion() {
    bool completed = true;
    for (int i = 0; i < tiles.length; i++) {
      if (tiles[i] != i) {
        completed = false;
        break;
      }
    }
    if (completed) {
      _timer?.cancel();
      setState(() {
        isCompleted = true;
      });
      _showCompletionDialog();
    }
  }

  void _showCompletionDialog() {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final gameProgressProvider = Provider.of<GameProgressProvider>(context, listen: false);
    final allLevels = PuzzleLevels.getLevels();
    final hasNextLevel = widget.level < allLevels.length;
    
    // Calculate score based on moves and time
    final baseScore = 100;
    final movesPenalty = moves * 2;
    final timeBonus = (40 - _secondsRemaining) * 3;
    final finalScore = (baseScore - movesPenalty + timeBonus).clamp(10, 300);
    
    // Save progress
    gameProgressProvider.completePuzzleLevel(widget.level, finalScore);
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('🎉 ${languageProvider.translate('congratulations')}!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(languageProvider.translate('puzzle_completed')),
            const SizedBox(height: 10),
            Text('${languageProvider.translate('level')}: ${widget.level}', 
              style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('${languageProvider.translate('moves')}: $moves', 
              style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('${languageProvider.translate('time')}: ${40 - _secondsRemaining}s', 
              style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.emoji_events, color: Colors.green.shade700, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Score: $finalScore',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Niveau ${widget.level + 1} débloqué!',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.green.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (!hasNextLevel)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: Text(languageProvider.translate('back')),
            ),
          if (hasNextLevel)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              child: Text(languageProvider.translate('back')),
            ),
          if (hasNextLevel)
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                // Passer au niveau suivant
                final nextLevel = allLevels[widget.level]; // level est 1-indexed
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => NetworkImagePuzzlePage(
                      level: nextLevel.level,
                      title: languageProvider.translate(nextLevel.titleKey),
                      imageUrl: nextLevel.imageUrl,
                      gridSize: nextLevel.gridSize,
                    ),
                  ),
                );
              },
              child: Text(languageProvider.translate('next_level')),
            ),
        ],
      ),
    );
  }

  void _showTimeExpiredDialog() {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text('⏰ ${languageProvider.translate('time_expired')}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(languageProvider.translate('time_expired_message')),
            const SizedBox(height: 10),
            Text('${languageProvider.translate('moves')}: $moves', 
              style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(languageProvider.translate('back')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _initializePuzzle();
                isCompleted = false;
                moves = 0;
              });
              _startTimer();
            },
            child: Text(languageProvider.translate('retry')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final puzzleSize = screenWidth * 0.9;
    final tileSize = puzzleSize / widget.gridSize;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: Icon(showNumbers ? Icons.numbers : Icons.image),
            onPressed: () {
              setState(() {
                showNumbers = !showNumbers;
              });
            },
            tooltip: showNumbers 
              ? languageProvider.translate('hide_numbers') 
              : languageProvider.translate('show_numbers'),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _initializePuzzle();
                isCompleted = false;
              });
              _startTimer();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInfoCard(
                  languageProvider.translate('level'), 
                  '${widget.level}', 
                  Icons.star,
                  languageProvider
                ),
                _buildInfoCard(
                  languageProvider.translate('moves'), 
                  '$moves', 
                  Icons.touch_app,
                  languageProvider
                ),
                _buildInfoCard(
                  languageProvider.translate('time'), 
                  '${_secondsRemaining}s', 
                  Icons.timer,
                  languageProvider,
                  color: _secondsRemaining <= 10 ? Colors.red : Colors.green,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Container(
              width: puzzleSize,
              height: puzzleSize,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.green.shade700, width: 3),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: widget.gridSize,
                    mainAxisSpacing: 2,
                    crossAxisSpacing: 2,
                  ),
                  itemCount: tiles.length,
                  itemBuilder: (context, index) {
                    final tileValue = tiles[index];
                    final isEmpty = tileValue == widget.gridSize * widget.gridSize - 1;

                    return GestureDetector(
                      onTap: () => _moveTile(index),
                      child: isEmpty
                          ? Container(
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                            )
                          : _buildImageTile(tileValue, tileSize),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(
              languageProvider.translate('puzzle_instruction'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade700,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageTile(int tileValue, double tileSize) {
    // Calculate the position of this tile in the original image
    final row = tileValue ~/ widget.gridSize;
    final col = tileValue % widget.gridSize;
    
    // Calculate the offset for this piece of the image
    final double xOffset = -col * tileSize;
    final double yOffset = -row * tileSize;
    final double imageSize = tileSize * widget.gridSize;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Stack(
        children: [
          // Image piece
          ClipRect(
            child: OverflowBox(
              alignment: Alignment.topLeft,
              maxWidth: imageSize,
              maxHeight: imageSize,
              child: Transform.translate(
                offset: Offset(xOffset, yOffset),
                child: Image.network(
                  widget.imageUrl,
                  width: imageSize,
                  height: imageSize,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: Colors.grey.shade200,
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                              : null,
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    // Fallback if image not found
                    return Container(
                      color: _getFallbackColor(tileValue),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _getIconForTile(tileValue),
                              size: tileSize * 0.4,
                              color: Colors.white,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${tileValue + 1}',
                              style: TextStyle(
                                fontSize: tileSize * 0.2,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          // Optional number overlay
          if (showNumbers)
            Positioned(
              bottom: 4,
              right: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${tileValue + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _getFallbackColor(int value) {
    final colors = [
      Colors.green.shade300,
      Colors.green.shade400,
      Colors.green.shade500,
      Colors.blue.shade300,
      Colors.blue.shade400,
      Colors.brown.shade300,
      Colors.teal.shade300,
      Colors.lightGreen.shade400,
    ];
    return colors[value % colors.length];
  }

  IconData _getIconForTile(int value) {
    final icons = [
      Icons.eco,
      Icons.local_florist,
      Icons.park,
      Icons.forest,
      Icons.water_drop,
      Icons.wb_sunny,
      Icons.cloud,
      Icons.pets,
      Icons.bug_report,
    ];
    return icons[value % icons.length];
  }

  Widget _buildInfoCard(String label, String value, IconData icon, LanguageProvider languageProvider, {Color? color}) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          children: [
            Icon(icon, color: color ?? Colors.green.shade700),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
