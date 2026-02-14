import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../flappy_bird_game.dart';

class Bird extends PositionComponent with HasGameRef<FlappyBirdGame>, CollisionCallbacks {
  static const double birdSize = 50.0;
  static const double defaultGravity = 800.0;
  static const double flapStrength = -350.0;
  static const double maxFallSpeed = 500.0;
  static const double rotationSpeed = 3.0;
  
  Vector2 velocity = Vector2.zero();
  double gravity = defaultGravity;
  bool isFrozen = false;
  double rotation = 0.0;
  
  // Animation variables
  double animationTime = 0.0;
  static const double animationSpeed = 0.12;
  int currentFrame = 0;
  static const int totalFrames = 4;
  double wingAngle = 0.0;
  
  Bird({required Vector2 position}) : super(position: position, size: Vector2.all(birdSize));
  
  @override
  Future<void> onLoad() async {
    await super.onLoad();
    
    // Add circular hitbox for collision detection
    add(CircleHitbox(
      radius: birdSize * 0.3,
      position: Vector2.all(birdSize * 0.2),
    ));
  }
  
  @override
  void update(double dt) {
    super.update(dt);
    
    if (!isFrozen) {
      // Apply gravity
      velocity.y += gravity * dt;
      
      // Clamp fall speed
      if (velocity.y > maxFallSpeed) {
        velocity.y = maxFallSpeed;
      }
      
      // Update position
      position.y += velocity.y * dt;
      
      // Update rotation based on velocity
      if (velocity.y < -50) {
        rotation = -0.5; // Tilt up when flapping
      } else if (velocity.y > 100) {
        rotation = 0.7; // Tilt down when falling
      } else {
        rotation = velocity.y * 0.003;
      }
      
      // Update wing animation
      animationTime += dt;
      if (animationTime >= animationSpeed) {
        animationTime = 0;
        currentFrame = (currentFrame + 1) % totalFrames;
      }
      
      // Calculate wing angle for smooth animation
      wingAngle = math.sin(currentFrame * math.pi / 2) * 0.6;
    }
  }
  
  @override
  void render(Canvas canvas) {
    super.render(canvas);
    
    canvas.save();
    
    // Apply rotation around center
    canvas.translate(size.x / 2, size.y / 2);
    canvas.rotate(rotation);
    canvas.translate(-size.x / 2, -size.y / 2);
    
    _drawRealisticBird(canvas);
    
    canvas.restore();
  }
  
  void _drawRealisticBird(Canvas canvas) {
    final center = Offset(size.x / 2, size.y / 2);
    
    // Draw shadow
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.2)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    canvas.drawCircle(center + const Offset(2, 2), birdSize * 0.35, shadowPaint);
    
    // Draw body with gradient (main body)
    final bodyGradient = RadialGradient(
      center: Alignment.topLeft,
      radius: 1.0,
      colors: [
        const Color(0xFFFFD700), // Gold
        const Color(0xFFFFA500), // Orange
        const Color(0xFFFF8C00), // Dark Orange
      ],
      stops: const [0.0, 0.5, 1.0],
    );
    
    final bodyPaint = Paint()
      ..shader = bodyGradient.createShader(
        Rect.fromCircle(center: center, radius: birdSize * 0.35),
      );
    
    canvas.drawCircle(center, birdSize * 0.35, bodyPaint);
    
    // Draw wing with animation
    _drawWing(canvas, center, wingAngle);
    
    // Draw belly (lighter spot)
    final bellyPaint = Paint()
      ..color = const Color(0xFFFFF8DC).withOpacity(0.7);
    canvas.drawOval(
      Rect.fromCenter(
        center: center + const Offset(5, 8),
        width: 20,
        height: 25,
      ),
      bellyPaint,
    );
    
    // Draw head outline
    final headPaint = Paint()
      ..color = const Color(0xFFFFD700)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center + const Offset(8, -8), birdSize * 0.28, headPaint);
    
    // Draw eye white
    final eyeWhitePaint = Paint()..color = Colors.white;
    canvas.drawCircle(center + const Offset(12, -10), 8, eyeWhitePaint);
    
    // Draw eye pupil with shine
    final eyePaint = Paint()..color = Colors.black;
    canvas.drawCircle(center + const Offset(14, -9), 4, eyePaint);
    
    // Eye shine
    final shinePaint = Paint()..color = Colors.white;
    canvas.drawCircle(center + const Offset(15, -10), 2, shinePaint);
    
    // Draw beak with gradient
    final beakGradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        const Color(0xFFFF6347), // Tomato red
        const Color(0xFFFF4500), // Red-Orange
      ],
    );
    
    final beakPath = Path()
      ..moveTo(center.dx + 18, center.dy - 8)
      ..lineTo(center.dx + 30, center.dy - 5)
      ..lineTo(center.dx + 28, center.dy - 2)
      ..lineTo(center.dx + 18, center.dy - 5)
      ..close();
    
    final beakPaint = Paint()
      ..shader = beakGradient.createShader(beakPath.getBounds());
    canvas.drawPath(beakPath, beakPaint);
    
    // Draw beak outline
    final beakOutlinePaint = Paint()
      ..color = const Color(0xFFCC3300)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawPath(beakPath, beakOutlinePaint);
    
    // Draw small feather details
    _drawFeatherDetails(canvas, center);
  }
  
  void _drawWing(Canvas canvas, Offset center, double angle) {
    canvas.save();
    canvas.translate(center.dx - 5, center.dy + 3);
    canvas.rotate(angle);
    
    // Wing gradient
    final wingGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        const Color(0xFFFF8C00), // Dark Orange
        const Color(0xFFFF6347), // Tomato
      ],
    );
    
    final wingPath = Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(-8, 8, -15, 5)
      ..quadraticBezierTo(-12, 2, -5, -2)
      ..close();
    
    final wingPaint = Paint()
      ..shader = wingGradient.createShader(wingPath.getBounds())
      ..style = PaintingStyle.fill;
    
    canvas.drawPath(wingPath, wingPaint);
    
    // Wing outline
    final wingOutlinePaint = Paint()
      ..color = const Color(0xFFCC3300).withOpacity(0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawPath(wingPath, wingOutlinePaint);
    
    canvas.restore();
  }
  
  void _drawFeatherDetails(Canvas canvas, Offset center) {
    final featherPaint = Paint()
      ..color = const Color(0xFFFF6347).withOpacity(0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    
    // Small feather strokes on the body
    for (int i = 0; i < 3; i++) {
      canvas.drawLine(
        center + Offset(-8 + i * 3, 5 + i * 2),
        center + Offset(-10 + i * 3, 8 + i * 2),
        featherPaint,
      );
    }
  }
  
  void flap() {
    if (!isFrozen) {
      velocity.y = flapStrength;
      currentFrame = 0;
      animationTime = 0;
      wingAngle = -0.6; // Wing up position
    }
  }
  
  void freeze() {
    isFrozen = true;
    velocity = Vector2.zero();
    rotation = 0;
  }
  
  void unfreeze() {
    isFrozen = false;
  }
  
  void updateGravity(double newGravity) {
    gravity = newGravity;
  }
  
  @override
  void onCollision(Set<Vector2> intersectionPoints, PositionComponent other) {
    super.onCollision(intersectionPoints, other);
    gameRef.onCollision();
  }
}
