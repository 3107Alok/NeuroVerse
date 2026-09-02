import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/app_provider.dart';
import '../../../../data/local/hive_service.dart' as app_hive;
import '../games/common/game_intro_screen.dart';
import '../games/memory_match/memory_match_screen.dart';
import '../games/pattern_path/pattern_path_screen.dart';
import '../games/focus_finder/focus_finder_screen.dart';

class PatientHomeTab extends StatelessWidget {
  const PatientHomeTab({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return 'Good morning';
    } else if (hour >= 12 && hour < 17) {
      return 'Good afternoon';
    } else if (hour >= 17 && hour < 21) {
      return 'Good evening';
    } else {
      return 'Good night';
    }
  }

  IconData _getGreetingIcon() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return Icons.wb_sunny_rounded;
    } else if (hour >= 12 && hour < 17) {
      return Icons.light_mode_rounded;
    } else if (hour >= 17 && hour < 21) {
      return Icons.wb_twilight_rounded;
    } else {
      return Icons.nights_stay_rounded;
    }
  }

  String _getGreetingEmoji() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return '🌅';
    } else if (hour >= 12 && hour < 17) {
      return '☀️';
    } else if (hour >= 17 && hour < 21) {
      return '🌇';
    } else {
      return '🌙';
    }
  }

  String _getGreetingSubtitle() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return 'Ready to kickstart your daily brain exercises?';
    } else if (hour >= 12 && hour < 17) {
      return 'Great afternoon for sharp cognitive exercises.';
    } else if (hour >= 17 && hour < 21) {
      return 'Unwind your evening with light brain training.';
    } else {
      return 'Gentle exercises before a restful sleep.';
    }
  }

  @override
  Widget build(BuildContext context) {
    // Get colors from theme
    final theme = Theme.of(context);

    final hiveService = context.read<app_hive.HiveService>();
    final mmLevel = hiveService.getGameDifficulty('memory_match');
    final ffLevel = hiveService.getGameDifficulty('focus_finder');
    final ppLevel = hiveService.getGameDifficulty('pattern_path');

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          context.read<AppProvider>().loadProgress();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Dynamic Time-Based Greeting Card (Emerald Gradient matching Caregiver Overview)
            Consumer<AppProvider>(
              builder: (context, appProvider, child) {
                final name = (appProvider.userName != null && appProvider.userName!.trim().isNotEmpty)
                    ? appProvider.userName!.trim()
                    : 'Champion';
                final greeting = _getGreeting();
                final icon = _getGreetingIcon();
                final emoji = _getGreetingEmoji();
                final subtitle = _getGreetingSubtitle();

                return Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00695C), Color(0xFF00897B)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00695C).withValues(alpha: 0.25),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, color: Colors.white, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$greeting, $name! $emoji',
                              style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                letterSpacing: 0.2,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.white70,
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            
            const SizedBox(height: 24),
            
            // Daily Tasks Header
            Text(
              'TODAY\'S TASKS',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold, 
                letterSpacing: 1.2,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            
            // Task Card 1: Memory Game
            InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => GameIntroScreen(
                      title: 'Memory Game',
                      description: 'Remember the objects\nand answer the questions.',
                      challengeCount: 10,
                      icon: Icons.psychology_rounded,
                      gameWidget: MemoryMatchScreen(difficulty: mmLevel),
                    ),
                  ),
                );
              },
              child: Consumer<AppProvider>(
                builder: (context, provider, child) {
                  final now = DateTime.now();
                  final todaySessions = provider.gameHistory.where((s) => 
                    s.gameId == 'memory_match' && 
                    s.timestamp.year == now.year && s.timestamp.month == now.month && s.timestamp.day == now.day
                  ).toList();
                  
                  final progress = todaySessions.isNotEmpty ? todaySessions.first.accuracyPercentage / 100.0 : 0.0;
                  final isStarted = todaySessions.isNotEmpty;
                  
                  return _buildTaskCard(
                    context: context,
                    icon: Icons.psychology_rounded,
                    title: 'Memory Game',
                    subtitle: 'Match all pairs • Level $mmLevel',
                    statusWidget: isStarted 
                      ? Row(
                          children: [
                            const Icon(Icons.play_circle_fill, size: 16, color: Color(0xFF00796B)),
                            const SizedBox(width: 6),
                            Text('Plays Today: ${todaySessions.length}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF00796B), fontSize: 12)),
                            const Spacer(),
                            Text('Best: ${(progress * 100).toInt()}%', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                          ],
                        )
                      : Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text('Not started', style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
                        ),
                  );
                },
              ),
            ),
            
            const SizedBox(height: 14),
            
            // Task Card 2: Focus Finder
            InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => GameIntroScreen(
                      title: 'Focus Finder',
                      description: 'Spot the odd one out\nas fast as you can.',
                      challengeCount: 1,
                      icon: Icons.center_focus_strong_rounded,
                      gameWidget: FocusFinderScreen(difficulty: ffLevel),
                    ),
                  ),
                );
              },
              child: Consumer<AppProvider>(
                builder: (context, provider, child) {
                  final now = DateTime.now();
                  final todaySessions = provider.gameHistory.where((s) => 
                    s.gameId == 'focus_finder' && 
                    s.timestamp.year == now.year && s.timestamp.month == now.month && s.timestamp.day == now.day
                  ).toList();
                  
                  final isStarted = todaySessions.isNotEmpty;
                  final progress = isStarted ? todaySessions.first.accuracyPercentage / 100.0 : 0.0;
                  
                  return _buildTaskCard(
                    context: context,
                    icon: Icons.center_focus_strong_rounded,
                    title: 'Focus Finder',
                    subtitle: 'Spot the difference • Level $ffLevel',
                    statusWidget: isStarted 
                      ? Row(
                          children: [
                            const Icon(Icons.play_circle_fill, size: 16, color: Color(0xFF00796B)),
                            const SizedBox(width: 6),
                            Text('Plays Today: ${todaySessions.length}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF00796B), fontSize: 12)),
                            const Spacer(),
                            Text('Best: ${(progress * 100).toInt()}%', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                          ],
                        )
                      : Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text('Not started', style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
                        ),
                  );
                }
              ),
            ),
            
            const SizedBox(height: 14),
            
            // Task Card 3: Pattern Game
            InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => GameIntroScreen(
                      title: 'Pattern Path',
                      description: 'Memorize the path\nand repeat it.',
                      challengeCount: 1,
                      icon: Icons.extension_rounded,
                      gameWidget: PatternPathScreen(difficulty: ppLevel),
                    ),
                  ),
                );
              },
              child: Consumer<AppProvider>(
                builder: (context, provider, child) {
                  final now = DateTime.now();
                  final todaySessions = provider.gameHistory.where((s) => 
                    s.gameId == 'pattern_path' && 
                    s.timestamp.year == now.year && s.timestamp.month == now.month && s.timestamp.day == now.day
                  ).toList();
                  
                  final isCompleted = todaySessions.isNotEmpty;
                  final progress = isCompleted ? todaySessions.first.accuracyPercentage / 100.0 : 0.0;
                  
                  return _buildTaskCard(
                    context: context,
                    icon: Icons.extension_rounded,
                    title: 'Pattern Path',
                    subtitle: 'Memorize the path • Level $ppLevel',
                    statusWidget: isCompleted
                      ? Row(
                          children: [
                            const Icon(Icons.play_circle_fill, size: 16, color: Color(0xFF00796B)),
                            const SizedBox(width: 6),
                            Text('Plays Today: ${todaySessions.length}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF00796B), fontSize: 12)),
                            const Spacer(),
                            Text('Best: ${(progress * 100).toInt()}%', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                          ],
                        )
                      : Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text('Not started', style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w600)),
                        ),
                  );
                }
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildTaskCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget statusWidget,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: isDark ? null : [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: isDark ? Colors.white12 : Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E2829) : const Color(0xFF00796B).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: const Color(0xFF00796B), size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: isDark ? Colors.white60 : Colors.grey.shade600,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 8),
                statusWidget,
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right_rounded, color: isDark ? Colors.white38 : Colors.grey.shade400, size: 22),
        ],
      ),
    );
  }
}
