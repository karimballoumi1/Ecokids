import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/game_progress_provider.dart';
import '../JsonModels/puzzle_level_model.dart';
import '../JsonModels/word_game_levels.dart';
import '../JsonModels/picture_matching_levels.dart';
import '../pages/network_image_puzzle_page.dart';
import '../pages/find_word_game_page.dart';
import '../pages/picture_matching_game_page.dart';
import '../pages/color_animal_game_page.dart';
import '../games/recycling_game_launcher.dart';
import '../JsonModels/color_animal_levels.dart';

class EnhancedHomePage extends StatefulWidget {
  const EnhancedHomePage({super.key});

  @override
  State<EnhancedHomePage> createState() => _EnhancedHomePageState();
}

class _EnhancedHomePageState extends State<EnhancedHomePage> 
    with TickerProviderStateMixin {
  late AnimationController _backgroundController;
  late AnimationController _cardController;
  late Animation<double> _cardAnimation;

  @override
  void initState() {
    super.initState();
    
    _backgroundController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();
    
    _cardController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _cardAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _cardController, curve: Curves.easeOutBack),
    );
    
    _cardController.forward();
    
    // Load game progress
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<GameProgressProvider>(context, listen: false).loadProgress();
    });
  }

  @override
  void dispose() {
    _backgroundController.dispose();
    _cardController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final gameProgressProvider = Provider.of<GameProgressProvider>(context);
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue.shade50,
              Colors.green.shade50,
              Colors.purple.shade50,
            ],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // Header with animation
              SliverToBoxAdapter(
                child: _buildHeader(context, languageProvider),
              ),
              
              // Progress Overview
              SliverToBoxAdapter(
                child: _buildProgressOverview(context, languageProvider, gameProgressProvider),
              ),
              
              // Recycling Game Featured Card
              SliverToBoxAdapter(
                child: _buildRecyclingGameFeaturedCard(context, languageProvider),
              ),
              
              // Word Games Section
              SliverToBoxAdapter(
                child: _buildWordGamesSection(context, languageProvider, gameProgressProvider),
              ),
              
              // Puzzle Games Section
              SliverToBoxAdapter(
                child: _buildPuzzleGamesSection(context, languageProvider, gameProgressProvider),
              ),
              
              // Picture Matching Games Section
              SliverToBoxAdapter(
                child: _buildPictureMatchingGamesSection(context, languageProvider, gameProgressProvider),
              ),

              // Color Animal Games Section
              SliverToBoxAdapter(
                child: _buildColorAnimalGamesSection(context, languageProvider, gameProgressProvider),
              ),
              
              // Recycling Game Section
              SliverToBoxAdapter(
                child: _buildRecyclingGameSection(context, languageProvider),
              ),
              
              // Bottom padding
              const SliverToBoxAdapter(
                child: SizedBox(height: 30),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, LanguageProvider languageProvider) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.shade400,
            Colors.purple.shade400,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.sports_esports,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      languageProvider.translate('games_title'),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      languageProvider.translate('games_subtitle'),
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressOverview(BuildContext context, LanguageProvider languageProvider, GameProgressProvider gameProgressProvider) {
    final puzzleProgress = gameProgressProvider.getPuzzleProgress();
    final wordProgress = gameProgressProvider.getWordProgress();
    final pictureMatchingProgress = gameProgressProvider.getPictureMatchingProgress();
    final colorAnimalProgress = gameProgressProvider.getColorAnimalProgress();
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            languageProvider.translate('your_progress'),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildProgressCard(
                  context,
                  languageProvider.translate('puzzle_games'),
                  puzzleProgress,
                  Icons.extension,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildProgressCard(
                  context,
                  languageProvider.translate('word_games'),
                  wordProgress,
                  Icons.text_fields,
                  Colors.purple,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildProgressCard(
                  context,
                  languageProvider.translate('picture_matching_games'),
                  pictureMatchingProgress,
                  Icons.photo_library,
                  Colors.teal,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildProgressCard(
                  context,
                  'Colors',
                  colorAnimalProgress,
                  Icons.palette,
                  Colors.orange,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(BuildContext context, String title, double progress, IconData icon, Color color) {
    final darkColor = Color.fromARGB(
      color.alpha,
      (color.red * 0.7).round(),
      (color.green * 0.7).round(),
      (color.blue * 0.7).round(),
    );
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: darkColor,
            ),
          ),
          const SizedBox(height: 8),
          Stack(
            children: [
              Container(
                height: 6,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              FractionallySizedBox(
                widthFactor: progress,
                child: Container(
                  height: 6,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${(progress * 100).toInt()}%',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: darkColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecyclingGameFeaturedCard(BuildContext context, LanguageProvider languageProvider) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: GestureDetector(
        onTap: () {
          RecyclingGameLauncher.launch(context);
        },
        child: Container(
          height: 200,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF66BB6A),
                const Color(0xFF388E3C),
                const Color(0xFF2E7D32),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.green.withOpacity(0.4),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Background pattern
              Positioned(
                right: -40,
                top: -40,
                child: Opacity(
                  opacity: 0.15,
                  child: Icon(
                    Icons.recycling,
                    size: 200,
                    color: Colors.white,
                  ),
                ),
              ),
              
              // NEW Badge
              Positioned(
                top: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.amber,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.star, size: 16, color: Colors.white),
                      SizedBox(width: 4),
                      Text(
                        'جديد',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Content
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Icon
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.recycling,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // Title
                    Text(
                      languageProvider.translate('recycling_game') ?? 'لعبة إعادة التدوير',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    
                    // Subtitle
                    Text(
                      languageProvider.translate('learn_recycling') ?? 
                      'العب وتعلم إعادة التدوير 🌍♻️',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // Features
                    Row(
                      children: [
                        _buildFeatureBadge('40 عنصر', Icons.category),
                        const SizedBox(width: 8),
                        _buildFeatureBadge('20 مستوى', Icons.trending_up),
                        const SizedBox(width: 8),
                        _buildFeatureBadge('8 أنواع', Icons.apps),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureBadge(String label, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.25),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: Colors.white,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPictureMatchingGamesSection(BuildContext context, LanguageProvider languageProvider, GameProgressProvider gameProgressProvider) {
    final pictureMatchingLevels = PictureMatchingLevel.getLevels();
    final currentLevel = gameProgressProvider.currentPictureMatchingLevel;
    
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.photo_library, color: const Color(0xFF00796B), size: 28),
              const SizedBox(width: 8),
              Text(
                languageProvider.translate('picture_matching_games'),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              Text(
                '${languageProvider.translate('level')} $currentLevel/${pictureMatchingLevels.length}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            languageProvider.translate('find_matching_pairs'),
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 16),
          _buildPictureMatchingGameCards(context, languageProvider, gameProgressProvider, pictureMatchingLevels),
        ],
      ),
    );
  }

  Widget _buildPictureMatchingGameCards(BuildContext context, LanguageProvider languageProvider, GameProgressProvider gameProgressProvider, List pictureMatchingLevels) {
    // Show only current level and next unlocked level
    final displayLevels = <int>[];
    for (int i = 1; i <= pictureMatchingLevels.length; i++) {
      if (gameProgressProvider.isPictureMatchingLevelUnlocked(i)) {
        displayLevels.add(i);
        if (displayLevels.length >= 3) break; // Show max 3 levels
      }
    }
    
    return SizedBox(
      height: 180,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: displayLevels.length,
        itemBuilder: (context, index) {
          final level = displayLevels[index];
          final status = gameProgressProvider.getPictureMatchingLevelStatus(level);
          final pictureMatchingLevel = pictureMatchingLevels[level - 1];
          
          return AnimatedBuilder(
            animation: _cardAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _cardAnimation.value,
                child: _buildPictureMatchingGameCard(context, languageProvider, gameProgressProvider, level, status, pictureMatchingLevel),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildPictureMatchingGameCard(BuildContext context, LanguageProvider languageProvider, GameProgressProvider gameProgressProvider, int level, PictureMatchingLevelStatus status, dynamic pictureMatchingLevel) {
    final isLocked = status == PictureMatchingLevelStatus.locked;
    final isCompleted = status == PictureMatchingLevelStatus.completed;
    
    return GestureDetector(
      onTap: isLocked ? null : () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PictureMatchingGamePage(startLevel: level),
          ),
        );
      },
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isLocked 
              ? [Colors.grey.shade300, Colors.grey.shade400]
              : isCompleted
                ? [Colors.green.shade400, Colors.green.shade600]
                : [const Color(0xFF26A69A), const Color(0xFF00796B)],
          ),
          boxShadow: [
            BoxShadow(
              color: isLocked 
                ? Colors.grey.withOpacity(0.2)
                : Colors.teal.withOpacity(0.3),
              blurRadius: 10,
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
                    Icons.photo_library,
                    size: 80,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            // Lock overlay
            if (isLocked)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.black.withOpacity(0.3),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.lock,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),
              ),
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${languageProvider.translate('level')} $level',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isLocked ? Colors.grey : Colors.teal,
                          ),
                        ),
                      ),
                      if (isCompleted)
                        const Icon(
                          Icons.check_circle,
                          color: Colors.white,
                          size: 20,
                        ),
                    ],
                  ),
                  const Spacer(),
                  Icon(
                    Icons.photo_library,
                    size: 32,
                    color: Colors.white.withOpacity(0.9),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    languageProvider.translate('picture_matching_game'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.timer,
                        size: 12,
                        color: Colors.white.withOpacity(0.8),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${pictureMatchingLevel.timeLimit}s',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                      if (isCompleted) ...[
                        const Spacer(),
                        Icon(
                          Icons.star,
                          size: 12,
                          color: Colors.white.withOpacity(0.8),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${gameProgressProvider.pictureMatchingScores[level] ?? 0}',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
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

  Widget _buildWordGamesSection(BuildContext context, LanguageProvider languageProvider, GameProgressProvider gameProgressProvider) {
    final wordLevels = WordGameLevel.getLevels();
    final currentLevel = gameProgressProvider.currentWordLevel;
    
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.text_fields, color: const Color(0xFF7B1FA2), size: 28),
              const SizedBox(width: 8),
              Text(
                languageProvider.translate('word_games'),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              Text(
                '${languageProvider.translate('level')} $currentLevel/${wordLevels.length}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            languageProvider.translate('test_vocabulary'),
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 16),
          _buildWordGameCards(context, languageProvider, gameProgressProvider, wordLevels),
        ],
      ),
    );
  }

  Widget _buildWordGameCards(BuildContext context, LanguageProvider languageProvider, GameProgressProvider gameProgressProvider, List wordLevels) {
    // Show only current level and next unlocked level
    final displayLevels = <int>[];
    for (int i = 1; i <= wordLevels.length; i++) {
      if (gameProgressProvider.isWordLevelUnlocked(i)) {
        displayLevels.add(i);
        if (displayLevels.length >= 3) break; // Show max 3 levels
      }
    }
    
    return SizedBox(
      height: 180,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: displayLevels.length,
        itemBuilder: (context, index) {
          final level = displayLevels[index];
          final status = gameProgressProvider.getWordLevelStatus(level);
          final wordLevel = wordLevels[level - 1];
          
          return AnimatedBuilder(
            animation: _cardAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _cardAnimation.value,
                child: _buildWordGameCard(context, languageProvider, gameProgressProvider, level, status, wordLevel),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildWordGameCard(BuildContext context, LanguageProvider languageProvider, GameProgressProvider gameProgressProvider, int level, WordLevelStatus status, dynamic wordLevel) {
    final isLocked = status == WordLevelStatus.locked;
    final isCompleted = status == WordLevelStatus.completed;
    
    return GestureDetector(
      onTap: isLocked ? null : () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FindWordGamePage(startLevel: level),
          ),
        );
      },
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isLocked 
              ? [Colors.grey.shade300, Colors.grey.shade400]
              : isCompleted
                ? [Colors.green.shade400, Colors.green.shade600]
                : [const Color(0xFF9C27B0), const Color(0xFF7B1FA2)],
          ),
          boxShadow: [
            BoxShadow(
              color: isLocked 
                ? Colors.grey.withOpacity(0.2)
                : Colors.purple.withOpacity(0.3),
              blurRadius: 10,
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
                    Icons.text_fields,
                    size: 80,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            // Lock overlay
            if (isLocked)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.black.withOpacity(0.3),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.lock,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),
              ),
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${languageProvider.translate('level')} $level',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isLocked ? Colors.grey : Colors.purple,
                          ),
                        ),
                      ),
                      if (isCompleted)
                        const Icon(
                          Icons.check_circle,
                          color: Colors.white,
                          size: 20,
                        ),
                    ],
                  ),
                  const Spacer(),
                  Icon(
                    Icons.text_fields,
                    size: 32,
                    color: Colors.white.withOpacity(0.9),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    languageProvider.translate('find_word_game'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.timer,
                        size: 12,
                        color: Colors.white.withOpacity(0.8),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${wordLevel.time}s',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                      if (isCompleted) ...[
                        const Spacer(),
                        Icon(
                          Icons.star,
                          size: 12,
                          color: Colors.white.withOpacity(0.8),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${gameProgressProvider.wordScores[level] ?? 0}',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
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

  Widget _buildPuzzleGamesSection(BuildContext context, LanguageProvider languageProvider, GameProgressProvider gameProgressProvider) {
    final puzzleLevels = PuzzleLevels.getLevels();
    final currentLevel = gameProgressProvider.currentPuzzleLevel;
    
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.extension, color: const Color(0xFF2E7D32), size: 28),
              const SizedBox(width: 8),
              Text(
                languageProvider.translate('puzzle_games_title'),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              Text(
                '${languageProvider.translate('level')} $currentLevel/${puzzleLevels.length}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            languageProvider.translate('puzzle_games_subtitle'),
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 16),
          _buildPuzzleGameCards(context, languageProvider, gameProgressProvider, puzzleLevels),
        ],
      ),
    );
  }

  Widget _buildPuzzleGameCards(BuildContext context, LanguageProvider languageProvider, GameProgressProvider gameProgressProvider, List<PuzzleLevel> puzzleLevels) {
    // Show only current level and next unlocked level
    final displayLevels = <PuzzleLevel>[];
    for (int i = 1; i <= puzzleLevels.length; i++) {
      if (gameProgressProvider.isPuzzleLevelUnlocked(i)) {
        displayLevels.add(puzzleLevels[i - 1]);
        if (displayLevels.length >= 3) break; // Show max 3 levels
      }
    }
    
    return SizedBox(
      height: 180,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: displayLevels.length,
        itemBuilder: (context, index) {
          final level = displayLevels[index];
          final status = gameProgressProvider.getPuzzleLevelStatus(level.level);
          
          return AnimatedBuilder(
            animation: _cardAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _cardAnimation.value,
                child: _buildPuzzleGameCard(context, languageProvider, gameProgressProvider, level, status),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildPuzzleGameCard(BuildContext context, LanguageProvider languageProvider, GameProgressProvider gameProgressProvider, PuzzleLevel level, PuzzleLevelStatus status) {
    final isLocked = status == PuzzleLevelStatus.locked;
    final isCompleted = status == PuzzleLevelStatus.completed;
    
    return GestureDetector(
      onTap: isLocked ? null : () {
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
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isLocked 
              ? [Colors.grey.shade300, Colors.grey.shade400]
              : isCompleted
                ? [Colors.green.shade400, Colors.green.shade600]
                : _getGradientColors(level.level),
          ),
          boxShadow: [
            BoxShadow(
              color: isLocked 
                ? Colors.grey.withOpacity(0.2)
                : _getGradientColors(level.level)[0].withOpacity(0.3),
              blurRadius: 10,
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
                    size: 80,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            // Lock overlay
            if (isLocked)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.black.withOpacity(0.3),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.lock,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),
              ),
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${languageProvider.translate('level')} ${level.level}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isLocked ? Colors.grey : _getGradientColors(level.level)[0],
                          ),
                        ),
                      ),
                      if (isCompleted)
                        const Icon(
                          Icons.check_circle,
                          color: Colors.white,
                          size: 20,
                        ),
                    ],
                  ),
                  const Spacer(),
                  Icon(
                    _getIconForLevel(level.level),
                    size: 32,
                    color: Colors.white.withOpacity(0.9),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    languageProvider.translate(level.titleKey),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.grid_on,
                        size: 12,
                        color: Colors.white.withOpacity(0.8),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${level.gridSize}x${level.gridSize}',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                      if (isCompleted) ...[
                        const Spacer(),
                        Icon(
                          Icons.star,
                          size: 12,
                          color: Colors.white.withOpacity(0.8),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          '${gameProgressProvider.puzzleScores[level.level] ?? 0}',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ],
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
      [const Color(0xFF66BB6A), const Color(0xFF2E7D32)],
      [const Color(0xFF26A69A), const Color(0xFF00695C)],
      [const Color(0xFF42A5F5), const Color(0xFF1565C0)],
      [const Color(0xFF9CCC65), const Color(0xFF558B2F)],
      [const Color(0xFF26C6DA), const Color(0xFF00838F)],
      [const Color(0xFFFFCA28), const Color(0xFFE65100)],
      [const Color(0xFF4CAF50), const Color(0xFF1B5E20)],
      [const Color(0xFFAB47BC), const Color(0xFF6A1B9A)],
      [const Color(0xFF5C6BC0), const Color(0xFF283593)],
      [const Color(0xFF1E88E5), const Color(0xFF0D47A1)],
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

  Widget _buildRecyclingGameSection(BuildContext context, LanguageProvider languageProvider) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.recycling, color: const Color(0xFF388E3C), size: 28),
              const SizedBox(width: 8),
              Text(
                languageProvider.translate('recycling_game') ?? 'Recycling Game',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.amber,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.star, size: 14, color: Colors.white),
                    SizedBox(width: 4),
                    Text(
                      'NEW',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            languageProvider.translate('learn_recycling') ?? 'Learn to recycle and save the planet!',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _buildRecyclingGameCard(context, languageProvider),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecyclingGameCard(BuildContext context, LanguageProvider languageProvider) {
    return AnimatedBuilder(
      animation: _cardAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _cardAnimation.value,
          child: GestureDetector(
            onTap: () {
              RecyclingGameLauncher.launch(context);
            },
            child: Container(
              width: 160,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFF66BB6A),
                    const Color(0xFF388E3C),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.green.withOpacity(0.3),
                    blurRadius: 10,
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
                          Icons.recycling,
                          size: 80,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  // Play button overlay
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                  // Content
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '20 ${languageProvider.translate('levels') ?? 'Levels'}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF388E3C),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Icon(
                          Icons.recycling,
                          size: 32,
                          color: Colors.white.withOpacity(0.9),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          languageProvider.translate('recycling_game') ?? 'Recycling',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(
                              Icons.category,
                              size: 12,
                              color: Colors.white.withOpacity(0.8),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '40 objects',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.white.withOpacity(0.8),
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              Icons.apps,
                              size: 12,
                              color: Colors.white.withOpacity(0.8),
                            ),
                            const SizedBox(width: 2),
                            Text(
                              '8 types',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.white.withOpacity(0.8),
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
          ),
        );
      },
    );
  }
  Widget _buildColorAnimalGamesSection(BuildContext context, LanguageProvider languageProvider, GameProgressProvider gameProgressProvider) {
    final colorLevels = ColorAnimalLevel.getLevels();
    final currentLevel = gameProgressProvider.currentColorAnimalLevel;
    
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.palette, color: Colors.orange.shade700, size: 28),
              const SizedBox(width: 8),
              Text(
                'Color Animals',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              Text(
                '${languageProvider.translate('level')} $currentLevel/${colorLevels.length}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Learn colors with animals',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 16),
          _buildColorAnimalGameCards(context, languageProvider, gameProgressProvider, colorLevels),
        ],
      ),
    );
  }

  Widget _buildColorAnimalGameCards(BuildContext context, LanguageProvider languageProvider, GameProgressProvider gameProgressProvider, List colorLevels) {
    // Show only current level and next unlocked level
    final displayLevels = <int>[];
    for (int i = 1; i <= colorLevels.length; i++) {
      if (gameProgressProvider.isColorAnimalLevelUnlocked(i)) {
        displayLevels.add(i);
        if (displayLevels.length >= 3) break; // Show max 3 levels
      }
    }
    
    return SizedBox(
      height: 180,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: displayLevels.length,
        itemBuilder: (context, index) {
          final level = displayLevels[index];
          final status = gameProgressProvider.getColorAnimalLevelStatus(level);
          final levelData = colorLevels[level - 1] as ColorAnimalLevel;
          
          return AnimatedBuilder(
            animation: _cardAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _cardAnimation.value,
                child: _buildColorAnimalGameCard(context, languageProvider, gameProgressProvider, level, status, levelData),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildColorAnimalGameCard(BuildContext context, LanguageProvider languageProvider, GameProgressProvider gameProgressProvider, int level, ColorAnimalLevelStatus status, ColorAnimalLevel levelData) {
    final isLocked = status == ColorAnimalLevelStatus.locked;
    final isCompleted = status == ColorAnimalLevelStatus.completed;
    
    return GestureDetector(
      onTap: isLocked ? null : () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ColorAnimalGamePage(startLevel: level),
          ),
        );
      },
      child: Container(
        width: 160,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isLocked 
              ? [Colors.grey.shade300, Colors.grey.shade400]
              : isCompleted
                ? [Colors.green.shade400, Colors.green.shade600]
                : [Colors.orange.shade400, Colors.deepOrange.shade400],
          ),
          boxShadow: [
            BoxShadow(
              color: isLocked 
                ? Colors.grey.withOpacity(0.2)
                : Colors.orange.withOpacity(0.3),
              blurRadius: 10,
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
                    Icons.palette,
                    size: 80,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            // Lock overlay
            if (isLocked)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: Colors.black.withOpacity(0.3),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.lock,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),
              ),
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${languageProvider.translate('level')} $level',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isLocked ? Colors.grey : Colors.orange,
                          ),
                        ),
                      ),
                      if (isCompleted)
                        const Icon(
                          Icons.check_circle,
                          color: Colors.white,
                          size: 20,
                        ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    levelData.animalEmoji,
                    style: const TextStyle(fontSize: 32),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    levelData.animalName,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.palette,
                        size: 12,
                        color: Colors.white.withOpacity(0.8),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Color',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white.withOpacity(0.8),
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
}
