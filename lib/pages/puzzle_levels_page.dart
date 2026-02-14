import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqlite_flutter_crud/JsonModels/puzzle_level_model.dart';
import 'package:sqlite_flutter_crud/pages/network_image_puzzle_page.dart';
import 'package:sqlite_flutter_crud/providers/language_provider.dart';

class PuzzleLevelsPage extends StatelessWidget {
  const PuzzleLevelsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final levels = PuzzleLevels.getLevels();

    return Scaffold(
      appBar: AppBar(
        title: Text(languageProvider.translate('puzzle_games_title')),
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.arrow_forward),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.green.shade50,
              Colors.white,
            ],
          ),
        ),
        child: GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.75,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: levels.length,
          itemBuilder: (context, index) {
            return _buildLevelCard(context, levels[index], languageProvider);
          },
        ),
      ),
    );
  }

  Widget _buildLevelCard(BuildContext context, PuzzleLevel level, LanguageProvider languageProvider) {
    return GestureDetector(
      onTap: level.isLocked
          ? null
          : () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => NetworkImagePuzzlePage(
                    level: level.level,
                    title: languageProvider.translate(level.titleKey),
                    imageUrl: level.imageUrl,
                    gridSize: level.gridSize,
                  ),
                ),
              );
            },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _getGradientColors(level.level),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Background pattern
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Opacity(
                  opacity: 0.1,
                  child: Icon(
                    _getIconForLevel(level.level),
                    size: 120,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${languageProvider.translate('level')} ${level.level}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: _getGradientColors(level.level)[0],
                          ),
                        ),
                      ),
                      if (level.isLocked)
                        const Icon(
                          Icons.lock,
                          color: Colors.white,
                          size: 20,
                        ),
                    ],
                  ),
                  const Spacer(),
                  Icon(
                    _getIconForLevel(level.level),
                    size: 50,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    languageProvider.translate(level.titleKey),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.grid_on,
                        size: 16,
                        color: Colors.white.withOpacity(0.9),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${level.gridSize}x${level.gridSize}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.star,
                        size: 16,
                        color: Colors.white.withOpacity(0.9),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        languageProvider.translate(level.difficultyKey),
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Color> _getGradientColors(int level) {
    final gradients = [
      [Colors.green.shade400, Colors.green.shade700],
      [Colors.teal.shade400, Colors.teal.shade700],
      [Colors.blue.shade400, Colors.blue.shade700],
      [Colors.lightGreen.shade400, Colors.lightGreen.shade700],
      [Colors.cyan.shade400, Colors.cyan.shade700],
      [Colors.amber.shade400, Colors.orange.shade700],
      [Colors.green.shade600, Colors.green.shade900],
      [Colors.purple.shade400, Colors.purple.shade700],
      [Colors.indigo.shade400, Colors.indigo.shade700],
      [Colors.blue.shade600, Colors.blue.shade900],
    ];
    return gradients[(level - 1) % gradients.length];
  }

  IconData _getIconForLevel(int level) {
    final icons = [
      Icons.flutter_dash,
      Icons.water,
      Icons.terrain,
      Icons.waves,
      Icons.beach_access,
      Icons.wb_sunny,
      Icons.forest,
      Icons.nights_stay,
      Icons.water_drop,
      Icons.waterfall_chart,
    ];
    return icons[(level - 1) % icons.length];
  }
}
