class PuzzleLevel {
  final int level;
  final String title;
  final String titleKey; // Translation key
  final String imageUrl;
  final int gridSize; // 2x2, 3x3, 4x4, etc.
  final int moves;
  final String difficulty;
  final String difficultyKey; // Translation key
  final bool isLocked;

  PuzzleLevel({
    required this.level,
    required this.title,
    required this.titleKey,
    required this.imageUrl,
    required this.gridSize,
    required this.moves,
    required this.difficulty,
    required this.difficultyKey,
    this.isLocked = false,
  });
}

// Nature-themed puzzle levels with real images
class PuzzleLevels {
  static List<PuzzleLevel> getLevels() {
    return [
      PuzzleLevel(
        level: 1,
        title: 'Papillon Coloré',
        titleKey: 'level1_title',
        imageUrl: 'https://images.unsplash.com/photo-1526336024174-e58f5cdd8e13?w=800&h=800&fit=crop',
        gridSize: 2,
        moves: 0,
        difficulty: 'Très Facile',
        difficultyKey: 'very_easy',
        isLocked: false,
      ),
      PuzzleLevel(
        level: 2,
        title: 'Forêt Mystique',
        titleKey: 'level2_title',
        imageUrl: 'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=800&h=800&fit=crop',
        gridSize: 2,
        moves: 0,
        difficulty: 'Facile',
        difficultyKey: 'easy',
        isLocked: false,
      ),
      PuzzleLevel(
        level: 3,
        title: 'Montagne Majestueuse',
        titleKey: 'level3_title',
        imageUrl: 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=800&h=800&fit=crop',
        gridSize: 3,
        moves: 0,
        difficulty: 'Facile',
        difficultyKey: 'easy',
        isLocked: false,
      ),
      PuzzleLevel(
        level: 4,
        title: 'Océan Turquoise',
        titleKey: 'level4_title',
        imageUrl: 'https://images.unsplash.com/photo-1505142468610-359e7d316be0?w=800&h=800&fit=crop',
        gridSize: 3,
        moves: 0,
        difficulty: 'Moyen',
        difficultyKey: 'medium',
        isLocked: false,
      ),
      PuzzleLevel(
        level: 5,
        title: 'Plage Tropicale',
        titleKey: 'level5_title',
        imageUrl: 'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=800&h=800&fit=crop',
        gridSize: 3,
        moves: 0,
        difficulty: 'Moyen',
        difficultyKey: 'medium',
        isLocked: false,
      ),
      PuzzleLevel(
        level: 6,
        title: 'Coucher de Soleil',
        titleKey: 'level6_title',
        imageUrl: 'https://images.unsplash.com/photo-1495616811223-4d98c6e9c869?w=800&h=800&fit=crop',
        gridSize: 4,
        moves: 0,
        difficulty: 'Difficile',
        difficultyKey: 'hard',
        isLocked: false,
      ),
      PuzzleLevel(
        level: 7,
        title: 'Jungle Luxuriante',
        titleKey: 'level7_title',
        imageUrl: 'https://images.unsplash.com/photo-1516026672322-bc52d61a55d5?w=800&h=800&fit=crop',
        gridSize: 4,
        moves: 0,
        difficulty: 'Difficile',
        difficultyKey: 'hard',
        isLocked: false,
      ),
      PuzzleLevel(
        level: 8,
        title: 'Aurores Boréales',
        titleKey: 'level8_title',
        imageUrl: 'https://images.unsplash.com/photo-1531366936337-7c912a4589a7?w=800&h=800&fit=crop',
        gridSize: 4,
        moves: 0,
        difficulty: 'Très Difficile',
        difficultyKey: 'very_hard',
        isLocked: false,
      ),
      PuzzleLevel(
        level: 9,
        title: 'Récif Corallien',
        titleKey: 'level9_title',
        imageUrl: 'https://images.unsplash.com/photo-1559827260-dc66d52bef19?w=800&h=800&fit=crop',
        gridSize: 5,
        moves: 0,
        difficulty: 'Très Difficile',
        difficultyKey: 'very_hard',
        isLocked: false,
      ),
      PuzzleLevel(
        level: 10,
        title: 'Cascade Majestueuse',
        titleKey: 'level10_title',
        imageUrl: 'https://images.unsplash.com/photo-1432405972618-c60b0225b8f9?w=800&h=800&fit=crop',
        gridSize: 5,
        moves: 0,
        difficulty: 'Expert',
        difficultyKey: 'expert',
        isLocked: false,
      ),
    ];
  }
}
