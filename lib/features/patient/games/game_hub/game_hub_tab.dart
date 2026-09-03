import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../data/local/hive_service.dart' as app_hive;
import '../common/game_intro_screen.dart';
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
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Cognitive Games',
              style: theme.textTheme.displayLarge?.copyWith(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Select an exercise to train your memory, focus, and speed.',
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white70 : Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 0.95,
                children: [
                  _buildGameCard(
                    context,
                    'Memory Match',
                    'Visual Memory',
                    Icons.grid_view_rounded,
                    mmLevel,
                    'Match pairs of nature & tea garden symbols hidden behind tiles.',
                    2 + (mmLevel - 1),
                    '🌿 Assam Tea Estates Edition',
                    () => MemoryMatchScreen(difficulty: mmLevel),
                  ),
                  _buildGameCard(
                    context,
                    'Pattern Path',
                    'Sequential Logic',
                    Icons.timeline_rounded,
                    ppLevel,
                    'Memorize illuminated stones and trace the sacred root bridge trail.',
                    2 + ppLevel,
                    '🌱 Living Root Bridge Trail (Meghalaya)',
                    () => PatternPathScreen(difficulty: ppLevel),
                  ),
                  _buildGameCard(
                    context,
                    'Focus Finder',
                    'Attention & Speed',
                    Icons.center_focus_strong_rounded,
                    ffLevel,
                    'Spot the single unique wildlife symbol amidst the Kaziranga grassland.',
                    1,
                    '🦏 Kaziranga Safari Focus',
                    () => FocusFinderScreen(difficulty: ffLevel),
                  ),
                  _buildGameCard(
                    context,
                    'Memory Recall',
                    'Working Memory',
                    Icons.psychology_rounded,
                    mrLevel,
                    'Memorize North-East cultural words and pick them from the options.',
                    2 + (mrLevel ~/ 2),
                    '🏔️ North-East Heritage Echoes',
                    () => MemoryRecallScreen(difficulty: mrLevel),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGameCard(
    BuildContext context,
    String title,
    String category,
    IconData icon,
    int level,
    String description,
    int challengeCount,
    String themeTag,
    Widget Function() screenBuilder,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: isDark ? null : [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(color: isDark ? Colors.white12 : Colors.grey.shade200),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => GameIntroScreen(
                  title: title,
                  description: description,
                  challengeCount: challengeCount,
                  icon: icon,
                  themeTag: themeTag,
                  gameWidget: screenBuilder(),
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(14.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E2829) : const Color(0xFF00796B).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 30, color: const Color(0xFF00796B)),
                ),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  category,
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.white54 : Colors.grey.shade500,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00796B).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Level $level',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00796B),
                    ),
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

