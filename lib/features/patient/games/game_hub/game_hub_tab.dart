import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../data/local/hive_service.dart' as app_hive;
import '../common/game_intro_screen.dart';
import '../common/ner_illustrations.dart';
import '../common/daily_thought_card.dart';
import '../memory_match/memory_match_screen.dart';
import '../pattern_path/pattern_path_screen.dart';
import '../focus_finder/focus_finder_screen.dart';
import '../memory_recall/memory_recall_screen.dart';

class GameHubTab extends StatelessWidget {
  const GameHubTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hiveService = context.read<app_hive.HiveService>();
    final mmLevel = hiveService.getGameDifficulty('memory_match');
    final ppLevel = hiveService.getGameDifficulty('pattern_path');
    final ffLevel = hiveService.getGameDifficulty('focus_finder');
    final mrLevel = hiveService.getGameDifficulty('memory_recall');

    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header with title and subtitle (clean and spacious)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.eco_rounded, size: 24, color: Color(0xFF2E7D32)),
                    const SizedBox(width: 8),
                    Text(
                      'Cognitive Games',
                      style: theme.textTheme.displayLarge?.copyWith(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF1B3B36),
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  'Select an exercise to train memory, focus, and speed.',
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white70 : const Color(0xFF5A6E68),
                    height: 1.3,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 2x2 Grid of Culturally-Themed Game Cards
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.76,
              children: [
                _buildGameCard(
                  context: context,
                  title: 'Memory Match',
                  category: 'Visual Memory',
                  visual: GameHubVisual.memoryMatch,
                  level: mmLevel,
                  description: 'Match pairs of nature & tea garden symbols hidden behind tiles.',
                  challengeCount: 2 + (mmLevel - 1),
                  themeTag: '🌿 Assam Tea Estates Edition',
                  cardBg: const Color(0xFFFFF5F7),
                  borderColor: const Color(0xFFFED7E2),
                  accentColor: const Color(0xFFD81B60),
                  screenBuilder: () => MemoryMatchScreen(difficulty: mmLevel),
                ),
                _buildGameCard(
                  context: context,
                  title: 'Pattern Path',
                  category: 'Sequential Logic',
                  visual: GameHubVisual.patternPath,
                  level: ppLevel,
                  description: 'Memorize illuminated stones and trace the root bridge trail.',
                  challengeCount: 2 + ppLevel,
                  themeTag: '🌱 Living Root Bridge Trail (Meghalaya)',
                  cardBg: const Color(0xFFF0FDF4),
                  borderColor: const Color(0xFFBBF7D0),
                  accentColor: const Color(0xFF16A34A),
                  screenBuilder: () => PatternPathScreen(difficulty: ppLevel),
                ),
                _buildGameCard(
                  context: context,
                  title: 'Focus Finder',
                  category: 'Attention & Speed',
                  visual: GameHubVisual.focusFinder,
                  level: ffLevel,
                  description: 'Spot the single unique wildlife symbol in the grassland.',
                  challengeCount: 1,
                  themeTag: '🦏 Kaziranga Safari Focus',
                  cardBg: const Color(0xFFFFFBEB),
                  borderColor: const Color(0xFFFDE68A),
                  accentColor: const Color(0xFFD97706),
                  screenBuilder: () => FocusFinderScreen(difficulty: ffLevel),
                ),
                _buildGameCard(
                  context: context,
                  title: 'Memory Recall',
                  category: 'Working Memory',
                  visual: GameHubVisual.memoryRecall,
                  level: mrLevel,
                  description: 'Memorize North-East cultural words and recall them.',
                  challengeCount: 2 + (mrLevel ~/ 2),
                  themeTag: '🏔️ North-East Heritage Echoes',
                  cardBg: const Color(0xFFF0F4F8),
                  borderColor: const Color(0xFFD1E2EE),
                  accentColor: const Color(0xFF2563EB),
                  screenBuilder: () => MemoryRecallScreen(difficulty: mrLevel),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Positive Calming Thought Card (Guaranteed distinct from Home page)
            DailyThoughtCard(
              page: DailyThoughtPage.games,
              isDark: isDark,
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildGameCard({
    required BuildContext context,
    required String title,
    required String category,
    required GameHubVisual visual,
    required int level,
    required String description,
    required int challengeCount,
    required String themeTag,
    required Color cardBg,
    required Color borderColor,
    required Color accentColor,
    required Widget Function() screenBuilder,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? theme.cardColor : cardBg,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? Colors.white12 : borderColor,
          width: 1.2,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => GameIntroScreen(
                  title: title,
                  description: description,
                  challengeCount: challengeCount,
                  icon: Icons.psychology_rounded,
                  themeTag: themeTag,
                  visual: visual,
                  gameWidget: screenBuilder(),
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Illustration container shifted slightly toward the left
                Container(
                  width: 58,
                  height: 58,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF263238) : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: borderColor.withValues(alpha: 0.8),
                    ),
                  ),
                  child: Center(
                    child: GameHubIllustration(
                      visual: visual,
                      size: 50,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Category tag
                Text(
                  category,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: accentColor,
                    letterSpacing: 0.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),

                // Title
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1B3B36),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),

                // Level pill & arrow
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Level $level',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: accentColor,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 15,
                      color: accentColor,
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Readable description
                Expanded(
                  child: Text(
                    description,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.white60 : const Color(0xFF64748B),
                      height: 1.25,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

