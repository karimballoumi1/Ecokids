import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sqlite_flutter_crud/JsonModels/color_animal_levels.dart';
import 'package:sqlite_flutter_crud/providers/game_progress_provider.dart';

class ColorAnimalGamePage extends StatefulWidget {
  final int startLevel;

  const ColorAnimalGamePage({Key? key, this.startLevel = 1}) : super(key: key);

  @override
  State<ColorAnimalGamePage> createState() => _ColorAnimalGamePageState();
}

class _ColorAnimalGamePageState extends State<ColorAnimalGamePage> {
  late PageController _pageController;
  late ConfettiController _confettiController;
  int _currentLevelIndex = 0;
  
  // Drawing state
  List<DrawingPoint?> _drawingPoints = [];
  Color _selectedColor = Colors.black;
  double _strokeWidth = 5.0;
  bool _isLevelCompleted = false;

  @override
  void initState() {
    super.initState();
    _currentLevelIndex = widget.startLevel - 1;
    _pageController = PageController(initialPage: _currentLevelIndex);
    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
    
    // Set initial color based on first level options or default
    final levels = ColorAnimalLevel.getLevels();
    if (levels.isNotEmpty && levels[_currentLevelIndex].options.isNotEmpty) {
      _selectedColor = levels[_currentLevelIndex].options.first;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _handleLevelComplete(ColorAnimalLevel levelData) {
    // Check if the user used the correct color
    bool usedCorrectColor = _drawingPoints.any((point) => 
      point != null && point.paint.color.value == levelData.targetColor.value
    );

    if (!usedCorrectColor) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please use the ${levelData.targetColorName} color to color the ${levelData.animalName}!'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isLevelCompleted = true;
    });
    _confettiController.play();
    
    // Save progress
    final gameProgress = Provider.of<GameProgressProvider>(context, listen: false);
    gameProgress.completeColorAnimalLevel(levelData.level, 100);

    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
         showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => _buildCompletionDialog(),
        );
      }
    });
  }

  Widget _buildCompletionDialog() {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Awesome!', textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.brush, color: Colors.purple, size: 60),
          SizedBox(height: 16),
          Text('Great coloring!', textAlign: TextAlign.center),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            _nextLevel();
          },
          child: const Text('Next Level', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  void _nextLevel() {
    final levels = ColorAnimalLevel.getLevels();
    if (_currentLevelIndex < levels.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
      setState(() {
        _currentLevelIndex++;
        _isLevelCompleted = false;
        _drawingPoints.clear();
         // Reset selected color for new level
        if (levels[_currentLevelIndex].options.isNotEmpty) {
          _selectedColor = levels[_currentLevelIndex].options.first;
        }
      });
    } else {
      Navigator.of(context).pop(); // Go back to home if all levels done
    }
  }

  @override
  Widget build(BuildContext context) {
    final levels = ColorAnimalLevel.getLevels();

    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.blue.shade50, Colors.purple.shade50],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(levels[_currentLevelIndex]),
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: levels.length,
                    itemBuilder: (context, index) {
                      return _buildDrawingLevel(levels[index]);
                    },
                  ),
                ),
                _buildPalette(levels[_currentLevelIndex]),
              ],
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(ColorAnimalLevel levelData) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.black87),
            onPressed: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Text(
              'Color the ${levelData.animalName} ${levelData.targetColorName}!',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.blue),
            onPressed: () {
              setState(() {
                _drawingPoints.clear();
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDrawingLevel(ColorAnimalLevel levelData) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                // 1. Drawing Canvas (Bottom Layer)
                SizedBox(
                  width: 300,
                  height: 350,
                  child: GestureDetector(
                    onPanStart: (details) {
                      setState(() {
                        _drawingPoints.add(DrawingPoint(
                          offset: details.localPosition,
                          paint: Paint()
                            ..color = _selectedColor
                            ..isAntiAlias = true
                            ..strokeWidth = _strokeWidth
                            ..strokeCap = StrokeCap.round,
                        ));
                      });
                    },
                    onPanUpdate: (details) {
                      setState(() {
                        _drawingPoints.add(DrawingPoint(
                          offset: details.localPosition,
                          paint: Paint()
                            ..color = _selectedColor
                            ..isAntiAlias = true
                            ..strokeWidth = _strokeWidth
                            ..strokeCap = StrokeCap.round,
                        ));
                      });
                    },
                    onPanEnd: (details) {
                      setState(() {
                        _drawingPoints.add(null);
                      });
                    },
                    child: CustomPaint(
                      painter: _DrawingPainter(_drawingPoints),
                      size: Size.infinite,
                    ),
                  ),
                ),
                
                // 2. The Animal Outline (Top Layer)
                // This acts as the "lines" of the coloring book.
                IgnorePointer(
                  child: levelData.svgUrl != null
                    ? SvgPicture.network(
                        levelData.svgUrl!,
                        width: 300,
                        height: 300,
                        placeholderBuilder: (context) => _buildEmojiFallback(levelData),
                        // Attempt to colorize the outline black if strictly needed, 
                        // but most coloring SVGs are already black outlines.
                      )
                    : _buildEmojiFallback(levelData),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmojiFallback(ColorAnimalLevel levelData) {
    return Stack(
      children: [
        Center(
          child: Text(
            levelData.animalEmoji,
            style: TextStyle(
              fontSize: 250,
              color: Colors.grey.withOpacity(0.3),
            ),
          ),
        ),
        Center(
          child: ColorFiltered(
             colorFilter: const ColorFilter.mode(Colors.grey, BlendMode.srcIn),
             child: Text(
               levelData.animalEmoji,
               style: const TextStyle(fontSize: 250),
             ),
          ),
        ),
      ],
    );
  }
  
  // Correction for offset calculation: Ideally use a LayoutBuilder/GlobalKey for precise canvas coordinates
  // But for this simple version, we'll make the GestureDetector wrap the drawing area tightly.
  // Let's refine _buildDrawingLevel to be more robust for coordinates.

  Widget _buildPalette(ColorAnimalLevel levelData) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
               const Icon(Icons.border_color, size: 20, color: Colors.grey),
               const SizedBox(width: 8),
               Text('Target: ${levelData.targetColorName}', 
                 style: TextStyle(fontWeight: FontWeight.bold, color: levelData.targetColor)
               ),
            ],
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: levelData.options.map((color) {
                final isSelected = _selectedColor.value == color.value;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedColor = color;
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? Colors.black : Colors.transparent,
                        width: 3,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: color.withOpacity(0.4),
                          blurRadius: 5,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: isSelected 
                      ? const Icon(Icons.brush, color: Colors.white, size: 30)
                      : null,
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _handleLevelComplete(levelData),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
              child: const Text('I am Done!', style: TextStyle(fontSize: 18, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }
}

class DrawingPoint {
  Offset offset;
  Paint paint;

  DrawingPoint({required this.offset, required this.paint});
}

class _DrawingPainter extends CustomPainter {
  final List<DrawingPoint?> points;

  _DrawingPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    for (int i = 0; i < points.length - 1; i++) {
        if (points[i] != null && points[i + 1] != null) {
          canvas.drawLine(
            points[i]!.offset, 
            points[i + 1]!.offset, 
            points[i]!.paint
          );
        } else if (points[i] != null && points[i + 1] == null) {
          canvas.drawPoints(
            PointMode.points, 
            [points[i]!.offset], 
            points[i]!.paint
          );
        }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
