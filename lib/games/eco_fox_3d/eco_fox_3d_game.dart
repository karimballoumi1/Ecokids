import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

class EcoFox3DGame extends StatefulWidget {
  const EcoFox3DGame({super.key});

  @override
  State<EcoFox3DGame> createState() => _EcoFox3DGameState();
}

class _EcoFox3DGameState extends State<EcoFox3DGame> with TickerProviderStateMixin {
  late AnimationController _gameController;
  double _foxPositionX = 0; // -1 to 1
  double _roadOffset = 0;
  List<Obstacle> _obstacles = [];
  int _score = 0;
  bool _isGameOver = false;
  double _speed = 0.05;

  @override
  void initState() {
    super.initState();
    _gameController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..addListener(_updateGame);
    _gameController.repeat();
    
    _spawnObstacle();
  }

  void _updateGame() {
    if (_isGameOver) return;

    setState(() {
      _roadOffset = (_roadOffset + _speed) % 1.0;
      
      // Update obstacles
      for (var obstacle in _obstacles) {
        obstacle.z -= _speed;
      }

      // Check for collisions and remove old obstacles
      _obstacles.removeWhere((ob) {
        if (ob.z < 0.1) {
          if ((ob.x - _foxPositionX).abs() < 0.3) {
            _isGameOver = true;
            _gameController.stop();
          }
          if (ob.z < -0.2) {
            _score += 10;
            return true;
          }
        }
        return false;
      });

      if (_obstacles.isEmpty || _obstacles.last.z < 0.7) {
        _spawnObstacle();
      }
      
      _speed += 0.0001; // Increase difficulty
    });
  }

  void _spawnObstacle() {
    final random = math.Random();
    _obstacles.add(Obstacle(
      x: (random.nextDouble() * 2) - 1, // -1 to 1
      z: 1.5, // Start far away
      type: random.nextInt(3),
    ));
  }

  void _resetGame() {
    setState(() {
      _foxPositionX = 0;
      _obstacles = [];
      _score = 0;
      _isGameOver = false;
      _speed = 0.05;
    });
    _gameController.repeat();
  }

  @override
  void dispose() {
    _gameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onHorizontalDragUpdate: (details) {
          setState(() {
            _foxPositionX += details.delta.dx / (MediaQuery.of(context).size.width / 2);
            _foxPositionX = _foxPositionX.clamp(-1.0, 1.0);
          });
        },
        child: Stack(
          children: [
            // Sky
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.blue, Colors.lightBlueAccent, Colors.white],
                ),
              ),
            ),
            
            // 3D Road
            Center(
              child: Transform(
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.002) // Perspective
                  ..rotateX(-math.pi / 2.5), // Tilt floor
                alignment: Alignment.center,
                child: Container(
                  width: MediaQuery.of(context).size.width * 2,
                  height: MediaQuery.of(context).size.height * 2,
                  decoration: BoxDecoration(
                    color: Colors.green.shade800,
                  ),
                  child: CustomPaint(
                    painter: RoadPainter(offset: _roadOffset),
                  ),
                ),
              ),
            ),

            // Obstacles (Rendered based on Z distance)
            ..._obstacles.map((ob) {
              double scale = 1.0 / (ob.z * 5 + 1);
              double screenX = MediaQuery.of(context).size.width / 2 + (ob.x * 200 * scale);
              double screenY = MediaQuery.of(context).size.height / 2 + (150 * scale);
              
              if (ob.z < 0) return const SizedBox();

              return Positioned(
                left: screenX - (50 * scale),
                top: screenY - (50 * scale),
                child: Opacity(
                  opacity: (ob.z > 1.2) ? (1.5 - ob.z) : 1.0,
                  child: Transform.scale(
                    scale: scale * 3,
                    child: Icon(
                      _getObstacleIcon(ob.type),
                      color: Colors.brown,
                      size: 40,
                    ),
                  ),
                ),
              );
            }).toList(),

            // Fox (The Player)
            Positioned(
              bottom: 100,
              left: MediaQuery.of(context).size.width / 2 + (_foxPositionX * 150) - 60,
              child: Hero(
                tag: 'fox',
                child: Image.asset(
                  'lib/assets/images/eco_fox.png',
                  width: 120,
                  height: 120,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.pets, size: 100, color: Colors.orange);
                  },
                ),
              ),
            ),

            // UI: Score
            Positioned(
              top: 50,
              left: 20,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  'Score: $_score',
                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            // Game Over Overlay
            if (_isGameOver)
              Container(
                color: Colors.black87,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'GAME OVER',
                        style: TextStyle(color: Colors.red, fontSize: 48, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Final Score: $_score',
                        style: const TextStyle(color: Colors.white, fontSize: 24),
                      ),
                      const SizedBox(height: 40),
                      ElevatedButton(
                        onPressed: _resetGame,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                        ),
                        child: const Text('RETRY', style: TextStyle(fontSize: 20)),
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('BACK TO HOME', style: TextStyle(color: Colors.white70)),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  IconData _getObstacleIcon(int type) {
    switch (type) {
      case 0: return Icons.delete_outline;
      case 1: return Icons.warning_amber_rounded;
      default: return Icons.science_outlined;
    }
  }
}

class Obstacle {
  double x;
  double z;
  int type;
  Obstacle({required this.x, required this.z, required this.type});
}

class RoadPainter extends CustomPainter {
  final double offset;
  RoadPainter({required this.offset});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 5;

    // Draw road markings (pseudo-3D lines)
    double centerY = size.height / 2;
    for (int i = 0; i < 10; i++) {
      double lineZ = (i / 10 + offset) % 1.0;
      double y = centerY + (lineZ * size.height / 2);
      
      // Horizontal dashed lines
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        paint,
      );
    }
    
    // Side lines
    canvas.drawLine(Offset(size.width * 0.3, 0), Offset(size.width * 0.3, size.height), paint);
    canvas.drawLine(Offset(size.width * 0.7, 0), Offset(size.width * 0.7, size.height), paint);
  }

  @override
  bool shouldRepaint(RoadPainter oldDelegate) => true;
}
