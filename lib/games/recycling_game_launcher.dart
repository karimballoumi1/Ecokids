import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'recycling_game/providers/recycling_game_provider.dart';
import 'recycling_game/screens/level_selection_screen.dart';

/// Launcher for the Recycling Game
/// 
/// This game teaches users about recycling by sorting 40 different objects
/// into their correct recycling bins across 20 challenging levels.
/// 
/// Features:
/// - 40+ 3D recyclable objects across 8 categories
/// - 20 levels with increasing difficulty
/// - Real-time gameplay with falling objects
/// - Combo system and scoring
/// - Progress tracking and star ratings
/// - Bilingual support (English/Arabic)
class RecyclingGameLauncher {
  static void launch(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChangeNotifierProvider(
          create: (_) => RecyclingGameProvider(),
          child: const LevelSelectionScreen(),
        ),
      ),
    );
  }
}
