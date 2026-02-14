# 🎮 Flappy Bird - Flutter + Flame Game

A complete Flappy Bird-style game built with **Flutter 3.x** and **Flame Engine**, featuring a progressive 10-level difficulty system!

## 🚀 Features

### Core Gameplay
- ✅ **Blue bird character** with smooth animations
- ✅ **Tap to flap** mechanics with gravity physics
- ✅ **Randomly generated pipes** (top and bottom)
- ✅ **Collision detection** using Flame's hitbox system
- ✅ **Score tracking** when passing between pipes
- ✅ **High score persistence** using SharedPreferences
- ✅ **60 FPS game loop** for smooth performance

### UI Screens
- 🎯 **Start Screen** - Shows high score and instructions
- 🎮 **Game Overlay** - Real-time score, level, and progress display
- 💀 **Game Over Screen** - Final stats, high score celebration, restart option

### Visual Design
- 🌅 Beautiful sky gradient background with clouds
- 🌱 Animated scrolling ground with grass details
- 🐦 Custom-rendered blue bird with rotation animation
- 🏗️ Detailed pipe design with caps and textures

## 🔥 10-Level Difficulty System

The game increases difficulty every **+5 points**. Each level introduces new challenges:

### Level 1 - Easy Mode
- **Pipe Speed:** 120 px/s (slow)
- **Gap Size:** 180 px (large)
- **Gravity:** Normal (800)
- Perfect for beginners!

### Level 2 - Faster Pipes
- **Pipe Speed:** 150 px/s ⬆️
- **Gap Size:** 180 px
- **Gravity:** Normal

### Level 3 - Smaller Gap
- **Pipe Speed:** 150 px/s
- **Gap Size:** 160 px ⬇️
- **Gravity:** Normal

### Level 4 - Speed Challenge
- **Pipe Speed:** 180 px/s ⬆️
- **Gap Size:** 150 px ⬇️
- **Gravity:** Normal
- Combined challenge!

### Level 5 - Moving Pipes
- **Pipe Speed:** 180 px/s
- **Gap Size:** 150 px
- **Gravity:** Normal
- ⚡ **NEW:** Pipes move vertically (slow oscillation)

### Level 6 - Heavy Bird
- **Pipe Speed:** 180 px/s
- **Gap Size:** 150 px
- **Gravity:** 900 ⬆️
- ⚡ Pipes continue moving
- Bird falls faster!

### Level 7 - Unpredictable
- **Pipe Speed:** 200 px/s ⬆️
- **Gap Size:** 140 px ⬇️
- **Gravity:** 900
- ⚡ Faster vertical pipe movement

### Level 8 - Expert Mode
- **Pipe Speed:** 220 px/s ⬆️
- **Gap Size:** 130 px ⬇️
- **Gravity:** 900
- ⚡ Even faster oscillation (1.2x)

### Level 9 - Master Mode
- **Pipe Speed:** 240 px/s ⬆️
- **Gap Size:** 120 px ⬇️
- **Gravity:** 950 ⬆️
- ⚡ Intense vertical oscillation (1.5x)

### Level 10 - EXTREME MODE 🔥
- **Pipe Speed:** 280 px/s ⚡⚡⚡
- **Gap Size:** 110 px (tiny!)
- **Gravity:** 1000 (max!)
- ⚡ Maximum oscillation speed (2.0x)
- **ULTIMATE CHALLENGE!**

## 📁 Project Structure

```
lib/games/flappy_bird/
├── flappy_bird_game.dart       # Main game engine
├── flappy_bird_page.dart       # Flutter UI wrapper
├── components/
│   ├── bird.dart               # Bird component with physics
│   ├── pipe.dart               # Pipe obstacles
│   ├── background.dart         # Sky and clouds
│   └── ground.dart             # Scrolling ground
├── managers/
│   ├── level_manager.dart      # 10-level difficulty system
│   └── score_manager.dart      # Score & high score handling
└── screens/
    └── game_overlay.dart       # In-game HUD
```

## 🎯 How to Play

1. **Launch the game** from the Game Launcher page
2. **Tap anywhere** on the start screen to begin
3. **Tap the screen** to make the bird flap upward
4. **Avoid pipes** and the ground
5. **Pass between pipes** to score points
6. **Reach +5 points** to level up
7. **Challenge yourself** to reach Level 10!

## 🛠️ Technical Implementation

### Dependencies
```yaml
dependencies:
  flame: ^1.10.1              # Game engine
  flame_audio: ^2.1.3         # Audio support (ready for sound effects)
  shared_preferences: ^2.2.2  # High score persistence
```

### Key Features
- **Flame Game Loop** - 60 FPS update cycle
- **Collision Detection** - Circle hitboxes for bird, rectangle hitboxes for pipes
- **State Management** - Start, Playing, GameOver states
- **Component-Based Architecture** - Modular game objects
- **Custom Rendering** - Canvas-based drawing for all sprites
- **Physics System** - Gravity, velocity, and flapping mechanics
- **Level Progression** - Dynamic difficulty adjustment

### Game Physics
- **Gravity:** 800-1000 (increases with levels)
- **Flap Strength:** -350 (upward velocity)
- **Max Fall Speed:** 500 (terminal velocity)
- **Bird Rotation:** Dynamic based on velocity

## 🎨 Visual Design

The game features a clean, colorful aesthetic:
- **Sky:** Light blue gradient (87CEEB → B0E2FF)
- **Bird:** Blue (5DADE2) with darker wing (3498DB)
- **Pipes:** Dark gray (2C3E50) with detailed caps
- **Ground:** Beige (DEB887) with grass (9ACD32)

## 🚀 Running the Game

### From Game Launcher
```dart
Navigator.pushNamed(context, '/games');
// Then select "Flappy Bird"
```

### Direct Navigation
```dart
Navigator.pushNamed(context, '/flappy_bird');
```

### From Main Menu
Navigate to **Games** → **Flappy Bird**

## 🏆 Scoring System

- **+1 point** for each pipe successfully passed
- **High score** automatically saved locally
- **Level up** every 5 points (max Level 10)
- **Progress indicator** shows points needed for next level

## 🎵 Future Enhancements (Ready to Implement)

The game is structured to easily add:
- 🔊 **Sound effects** (flame_audio already included)
- 🎵 **Background music**
- 🏅 **Achievements system**
- 📊 **Statistics tracking**
- 🌟 **Power-ups**
- 🎨 **Different bird skins**
- 🌍 **Different themes/backgrounds**

## 📝 Code Examples

### Launching the Game
```dart
// From anywhere in your app
Navigator.pushNamed(context, '/flappy_bird');
```

### Accessing High Score
```dart
final game = FlappyBirdGame();
await game.scoreManager.loadHighScore();
print('High Score: ${game.scoreManager.highScore}');
```

## 🐛 Troubleshooting

### Build Issues
If you encounter any build issues:
```bash
flutter clean
flutter pub get
flutter run
```

### Performance
The game runs at 60 FPS on most devices. If you experience lag:
- Close other apps
- Ensure you're running in release mode for production
- The game is optimized for mobile devices

## 📄 License

Part of the Flutter CRUD project.

## 👤 Developer Notes

Built with ❤️ using Flutter + Flame

**Game Design Highlights:**
- Progressive difficulty curve
- Smooth physics and animations
- Mobile-optimized controls
- Persistent high scores
- Clean, modular code architecture

**Performance Optimizations:**
- Efficient collision detection
- Component recycling for pipes
- Optimized rendering pipeline
- Minimal state updates

---

**Ready to play? Launch the game and challenge yourself to reach Level 10!** 🚀🎮
