import 'package:flutter/material.dart';
import 'dart:math';
import 'package:provider/provider.dart';
import 'package:sqlite_flutter_crud/providers/language_provider.dart';

class PuzzleGamePage extends StatefulWidget {
  final int level;
  final String title;
  final String imageUrl;
  final int gridSize;

  const PuzzleGamePage({
    super.key,
    required this.level,
    required this.title,
    required this.imageUrl,
    required this.gridSize,
  });

  @override
  State<PuzzleGamePage> createState() => _PuzzleGamePageState();
}

class _PuzzleGamePageState extends State<PuzzleGamePage> {
  late List<int> tiles;
  late int emptyTileIndex;
  int moves = 0;
  bool isCompleted = false;

  @override
  void initState() {
    super.initState();
    _initializePuzzle();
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

    // Check up
    if (row > 0) validMoves.add(emptyTileIndex - widget.gridSize);
    // Check down
    if (row < widget.gridSize - 1) validMoves.add(emptyTileIndex + widget.gridSize);
    // Check left
    if (col > 0) validMoves.add(emptyTileIndex - 1);
    // Check right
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
      setState(() {
        isCompleted = true;
      });
      _showCompletionDialog();
    }
  }

  void _showCompletionDialog() {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final isRTL = languageProvider.currentLanguage == 'ar';
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Directionality(
        textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
        child: AlertDialog(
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
                _initializePuzzle();
                setState(() {
                  isCompleted = false;
                  moves = 0;
                });
              },
              child: Text(languageProvider.translate('play_again')),
            ),
          ],
        ),
      ),
    );
  }

  Color _getColorForTile(int value) {
    // Generate nature-inspired colors based on tile position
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

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isRTL = languageProvider.currentLanguage == 'ar';
    final screenWidth = MediaQuery.of(context).size.width;
    final puzzleSize = screenWidth * 0.9;
    final tileSize = puzzleSize / widget.gridSize;

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.title),
          leading: IconButton(
            icon: Icon(isRTL ? Icons.arrow_forward : Icons.arrow_back),
            onPressed: () => Navigator.pop(context),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                setState(() {
                  _initializePuzzle();
                  isCompleted = false;
                });
              },
              tooltip: languageProvider.translate('restart'),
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
                _buildInfoCard(languageProvider.translate('level'), '${widget.level}', Icons.star),
                _buildInfoCard(languageProvider.translate('moves'), '$moves', Icons.touch_app),
                _buildInfoCard(languageProvider.translate('grid'), '${widget.gridSize}x${widget.gridSize}', Icons.grid_on),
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
                      child: Container(
                        decoration: BoxDecoration(
                          color: isEmpty ? Colors.grey.shade300 : _getColorForTile(tileValue),
                          border: Border.all(color: Colors.white, width: 1),
                        ),
                        child: isEmpty
                            ? null
                            : Center(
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
                      ),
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
              languageProvider.translate('puzzle_instructions'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade700,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String label, String value, IconData icon) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade50, Colors.blue.shade50],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green.shade100, width: 1),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: Colors.green.shade800, size: 20),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.green.shade900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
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
}
