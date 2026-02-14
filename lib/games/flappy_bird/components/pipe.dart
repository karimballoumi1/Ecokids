import 'dart:math';
import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'ground.dart';

class Pipe extends PositionComponent with CollisionCallbacks {
  static const double pipeWidth = 60.0;
  static const double minPipeHeight = 50.0;
  
  final Vector2 gameSize;
  final double pipeSpeed;
  final double gapSize;
  final bool verticalMovement;
  final double oscillationSpeed;
  
  late double topPipeHeight;
  late double bottomPipeY;
  bool scored = false;
  
  // For vertical movement
  double verticalOffset = 0;
  double verticalDirection = 1;
  final double verticalRange = 50.0;
  
  Pipe({
    required this.gameSize,
    required this.pipeSpeed,
    required this.gapSize,
    this.verticalMovement = false,
    this.oscillationSpeed = 1.0,
  }) : super(position: Vector2(gameSize.x, 0), size: Vector2(pipeWidth, gameSize.y));
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Randomly determine pipe heights
    final random = Random();
    final availableHeight = gameSize.y - Ground.groundHeight - gapSize;
    
    topPipeHeight = minPipeHeight + random.nextDouble() * (availableHeight - 2 * minPipeHeight);
    bottomPipeY = topPipeHeight + gapSize;
    
    // Add hitboxes for top and bottom pipes
    add(RectangleHitbox(
      position: Vector2(0, 0),
      size: Vector2(pipeWidth, topPipeHeight),
    ));
    
    add(RectangleHitbox(
      position: Vector2(0, bottomPipeY),
      size: Vector2(pipeWidth, gameSize.y - bottomPipeY - Ground.groundHeight),
    ));
  }
  
  @override
  void update(double dt) {
    super.update(dt);
    
    // Move pipe left
    position.x -= pipeSpeed * dt;
    
    // Vertical oscillation for higher levels
    if (verticalMovement) {
      verticalOffset += verticalDirection * oscillationSpeed * dt * 30;
      
      if (verticalOffset > verticalRange) {
        verticalOffset = verticalRange;
        verticalDirection = -1;
      } else if (verticalOffset < -verticalRange) {
        verticalOffset = -verticalRange;
        verticalDirection = 1;
      }
    }
  }
  
  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    final currentTopHeight = topPipeHeight + verticalOffset;
    final currentBottomY = bottomPipeY + verticalOffset;
    
    // Pipe colors
    final pipeColor = const Color(0xFF2C3E50);
    final pipeEdgeColor = const Color(0xFF34495E);
    final pipePaint = Paint()..color = pipeColor;
    final edgePaint = Paint()..color = pipeEdgeColor;
    
    // Draw top pipe
    canvas.drawRect(
      Rect.fromLTWH(0, 0, pipeWidth, currentTopHeight),
      pipePaint,
    );
    
    // Top pipe cap
    canvas.drawRect(
      Rect.fromLTWH(-5, currentTopHeight - 20, pipeWidth + 10, 20),
      edgePaint,
    );
    
    // Draw bottom pipe
    canvas.drawRect(
      Rect.fromLTWH(0, currentBottomY, pipeWidth, gameSize.y - currentBottomY - Ground.groundHeight),
      pipePaint,
    );
    
    // Bottom pipe cap
    canvas.drawRect(
      Rect.fromLTWH(-5, currentBottomY, pipeWidth + 10, 20),
      edgePaint,
    );
    
    // Add some detail lines
    final detailPaint = Paint()
      ..color = const Color(0xFF1A252F)
      ..strokeWidth = 2;
    
    // Top pipe details
    for (double i = 20; i < currentTopHeight - 20; i += 30) {
      canvas.drawLine(
        Offset(5, i),
        Offset(pipeWidth - 5, i),
        detailPaint,
      );
    }
    
    // Bottom pipe details
    for (double i = currentBottomY + 30; i < gameSize.y - Ground.groundHeight; i += 30) {
      canvas.drawLine(
        Offset(5, i),
        Offset(pipeWidth - 5, i),
        detailPaint,
      );
    }
  }
}
