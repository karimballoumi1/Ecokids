import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../flappy_bird_game.dart';

class Ground extends PositionComponent with HasGameRef<FlappyBirdGame> {
  static const double groundHeight = 100.0;
  double scrollOffset = 0;
  static const double scrollSpeed = 100.0;
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    size = Vector2(gameRef.size.x, groundHeight);
    position = Vector2(0, gameRef.size.y - groundHeight);
  }
  
  @override
  void update(double dt) {
    super.update(dt);
    scrollOffset += scrollSpeed * dt;
    if (scrollOffset >= 50) {
      scrollOffset = 0;
    }
  }
  
  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    // Ground (beige/brown color)
    final groundPaint = Paint()..color = const Color(0xFFDEB887);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, groundHeight),
      groundPaint,
    );
    
    // Grass on top
    final grassPaint = Paint()..color = const Color(0xFF9ACD32);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.x, groundHeight * 0.3),
      grassPaint,
    );
    
    // Draw grass blades
    final darkGrassPaint = Paint()
      ..color = const Color(0xFF7FB922)
      ..strokeWidth = 2;
    
    for (double x = -scrollOffset; x < size.x + scrollOffset; x += 10) {
      canvas.drawLine(
        Offset(x, groundHeight * 0.3),
        Offset(x + 2, groundHeight * 0.15),
        darkGrassPaint,
      );
    }
    
    // Add some ground details
    final detailPaint = Paint()
      ..color = const Color(0xFFCD853F)
      ..strokeWidth = 3;
    
    for (double x = -scrollOffset; x < size.x + scrollOffset; x += 50) {
      canvas.drawLine(
        Offset(x, groundHeight * 0.5),
        Offset(x + 20, groundHeight * 0.5),
        detailPaint,
      );
    }
  }
}
