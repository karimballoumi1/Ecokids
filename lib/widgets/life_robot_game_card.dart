import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../features/life_robot/presentation/pages/life_robot_page.dart';
import '../features/life_robot/presentation/providers/robot_provider.dart';
import '../providers/language_provider.dart';
import '../config/life_robot_config.dart';

/// Widget helper to add Life Robot game card to games section
class LifeRobotGameCard extends StatelessWidget {
  final String? geminiApiKey;

  const LifeRobotGameCard({
    Key? key,
    this.geminiApiKey,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isRtl = languageProvider.currentLanguage == 'ar';
    final apiKey = geminiApiKey ?? LifeRobotConfig.geminiApiKey;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => LifeRobotPage(
                geminiApiKey: apiKey,
              ),
          ),
        );
      },
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.indigo.shade400,
              Colors.purple.shade600,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.purple.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          children: [
            // Animated background
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Opacity(
                  opacity: 0.15,
                  child: const Icon(
                    Icons.psychology,
                    size: 140,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(20),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Robot Icon with glow
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.white.withOpacity(0.3),
                                  blurRadius: 15,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.psychology,
                              size: 50,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: isRtl
                                  ? CrossAxisAlignment.end
                                  : CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                // "AI Powered" Badge
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.9),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.auto_awesome,
                                        size: 12,
                                        color: Colors.purple.shade700,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        isRtl ? 'الذكاء الاصطناعي' : 'AI POWERED',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.purple.shade700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  isRtl ? 'روبوت الحياة' : 'Life Robot',
                                  textAlign: isRtl ? TextAlign.right : TextAlign.left,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  isRtl 
                                      ? 'مساعد ذكي بالصوت'
                                      : 'AI Voice Assistant',
                                  textAlign: isRtl ? TextAlign.right : TextAlign.left,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.white.withOpacity(0.9),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: isRtl
                                      ? MainAxisAlignment.end
                                      : MainAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.mic,
                                      size: 16,
                                      color: Colors.white.withOpacity(0.9),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.picture_as_pdf,
                                      size: 16,
                                      color: Colors.white.withOpacity(0.9),
                                    ),
                                    const SizedBox(width: 4),
                                    Icon(
                                      Icons.chat,
                                      size: 16,
                                      color: Colors.white.withOpacity(0.9),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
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
}

// ============================================================================
// How to add to games_section.dart:
// ============================================================================

/*
1. Import this file at the top of games_section.dart:
   import 'package:sqlite_flutter_crud/widgets/life_robot_game_card.dart';

2. Add this section before or after any existing game section:

Widget _buildLifeRobotSection(BuildContext context, LanguageProvider languageProvider) {
  return Container(
    margin: const EdgeInsets.symmetric(vertical: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.purple.shade100,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.psychology,
                  color: Colors.purple.shade700,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      languageProvider.currentLanguage == 'ar' 
                          ? 'مساعد الذكاء الاصطناعي'
                          : 'AI Assistant',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      languageProvider.currentLanguage == 'ar'
                          ? 'تحدث مع روبوتك الشخصي'
                          : 'Talk to your personal robot',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: LifeRobotGameCard(
            geminiApiKey: 'YOUR_GEMINI_API_KEY_HERE',
          ),
        ),
      ],
    ),
  );
}

3. Then add this in the build() method's Column children:
   _buildLifeRobotSection(context, languageProvider),
   const SizedBox(height: 20),
*/
