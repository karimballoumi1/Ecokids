import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../flappy_bird_game.dart';

class Background extends PositionComponent with HasGameRef<FlappyBirdGame> {
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    size = Vector2(gameRef.size.x, gameRef.size.y);
    position = Vector2.zero();
  }
  
  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    // Render nothing - the video background is handled by Flutter widgets
    // This allows the video to show through from behind the game canvas
  }
}
