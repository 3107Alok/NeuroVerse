import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/app_provider.dart';
import '../../../../data/local/hive_service.dart' as app_hive;
import '../../../../core/widgets/active_days_dialog.dart';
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
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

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
          child: Consumer<AppProvider>(
            builder: (context, appProvider, child) {
              final name = (appProvider.userName != null && appProvider.userName!.trim().isNotEmpty)
                  ? appProvider.userName!.trim()
                  : 'Champion';
              final greeting = _getGreeting();
              final icon = _getGreetingIcon();
              final subtitle = _getGreetingSubtitle();

              final now = DateTime.now();
              final todaySessions = appProvider.gameHistory.where((s) =>
                s.timestamp.year == now.year && s.timestamp.month == now.month && s.timestamp.day == now.day
              ).toList();

              final mmDone = todaySessions.any((s) => s.gameId == 'memory_match');
              final ffDone = todaySessions.any((s) => s.gameId == 'focus_finder');
              final ppDone = todaySessions.any((s) => s.gameId == 'pattern_path');
              final completedTasks = (mmDone ? 1 : 0) + (ffDone ? 1 : 0) + (ppDone ? 1 : 0);
              final streak = calculateTrainingStreak(appProvider.gameHistory);

              int todayAvgAcc = 0;
              if (todaySessions.isNotEmpty) {
                final totalAcc = todaySessions.fold<num>(0, (sum, s) => sum + s.accuracyPercentage);
                todayAvgAcc = (totalAcc / todaySessions.length).round();
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Dynamic Time-Based Greeting Card (No emojis, clinical & motivating)
                  Container(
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
                    child: Column(
                      children: [
                        Row(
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
                                    '$greeting, $name!',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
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
                        const SizedBox(height: 14),
                        // Goal progress inside card
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'Daily Workout Target',
                                          style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                                        ),
                                        Text(
                                          '$completedTasks / 3 Completed',
                                          style: const TextStyle(color: Color(0xFF80CBC4), fontSize: 12, fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: LinearProgressIndicator(
                                        value: completedTasks / 3.0,
                                        backgroundColor: Colors.white.withOpacity(0.2),
                                        valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF80CBC4)),
                                        minHeight: 5,
                                      ),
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

                  const SizedBox(height: 16),

                  // Quick Stats Glance (Streak with tap to open active days dialog)
                  Row(
                    children: [
                      // Streak Tile (Clickable)
                      Expanded(
                        child: InkWell(
                          onTap: () => showActiveDaysDialog(context, streak, appProvider.gameHistory),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.orange.withOpacity(0.3)),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.orange.withOpacity(0.06),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.withOpacity(0.12),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.local_fire_department_rounded, color: Colors.orange, size: 18),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '$streak Days',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: isDark ? Colors.white : Colors.black87,
                                        ),
                                      ),
                                      Text(
                                        'Streak 🔥',
                                        style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Today's Accuracy Tile
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFF00796B).withOpacity(0.2)),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.teal.withOpacity(0.04),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF00796B).withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF00796B), size: 18),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      todaySessions.isNotEmpty ? '$todayAvgAcc%' : '---',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: isDark ? Colors.white : Colors.black87,
                                      ),
                                    ),
                                    Text(
                                      'Today Acc',
                                      style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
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

                  const SizedBox(height: 20),

                  // Daily Tasks Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'TODAY\'S EXERCISES',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.bold, 
                          letterSpacing: 1.1,
                          fontSize: 13.5,
                          color: isDark ? Colors.white70 : Colors.black87,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00796B).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$completedTasks/3 Active',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF00796B)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
            
            // Task Card 1: Memory Game
            InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => GameIntroScreen(
                      title: 'Memory Match',
                      description: 'Match pairs of nature & tea garden symbols hidden behind tiles.',
                      challengeCount: 2 + (mmLevel - 1),
                      icon: Icons.psychology_rounded,
                      themeTag: '🌿 Assam Tea Estates Edition',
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
                    title: 'Memory Match',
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
                      description: 'Spot the unique wildlife symbol amidst the Kaziranga grassland.',
                      challengeCount: 1,
                      icon: Icons.center_focus_strong_rounded,
                      themeTag: '🦏 Kaziranga Safari Focus',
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
                      description: 'Memorize the stones and trace the sacred root bridge trail.',
                      challengeCount: 2 + ppLevel,
                      icon: Icons.extension_rounded,
                      themeTag: '🌱 Living Root Bridge Trail (Meghalaya)',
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
                },
              ),
            ),
          ],
        );
      },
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
