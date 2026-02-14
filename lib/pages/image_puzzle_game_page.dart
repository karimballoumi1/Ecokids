import 'package:flutter/material.dart';
import 'dart:math';

class ImagePuzzleGamePage extends StatefulWidget {
  final int level;
  final String title;
  final String imageUrl;
  final int gridSize;

  const ImagePuzzleGamePage({
    super.key,
    required this.level,
    required this.title,
    required this.imageUrl,
    required this.gridSize,
  });

  @override
  State<ImagePuzzleGamePage> createState() => _ImagePuzzleGamePageState();
}

class _ImagePuzzleGamePageState extends State<ImagePuzzleGamePage> {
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
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('🎉 Félicitations!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Vous avez terminé le puzzle!'),
            const SizedBox(height: 10),
            Text('Niveau: ${widget.level}', style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('Mouvements: $moves', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Retour'),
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
            child: const Text('Rejouer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final puzzleSize = screenWidth * 0.9;
    final tileSize = puzzleSize / widget.gridSize;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
                _initializePuzzle();
                isCompleted = false;
              });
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
                _buildInfoCard('Niveau', '${widget.level}', Icons.star),
                _buildInfoCard('Mouvements', '$moves', Icons.touch_app),
                _buildInfoCard('Grille', '${widget.gridSize}x${widget.gridSize}', Icons.grid_on),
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
                                border: Border.all(color: Colors.white, width: 1),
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
              'Déplacez les tuiles pour reconstituer l\'image',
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
        border: Border.all(color: Colors.white, width: 1),
      ),
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          maxWidth: imageSize,
          maxHeight: imageSize,
          child: Transform.translate(
            offset: Offset(xOffset, yOffset),
            child: Image.asset(
              widget.imageUrl,
              width: imageSize,
              height: imageSize,
              fit: BoxFit.cover,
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

  Widget _buildInfoCard(String label, String value, IconData icon) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          children: [
            Icon(icon, color: Colors.green.shade700),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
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
