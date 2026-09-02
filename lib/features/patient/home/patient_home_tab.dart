import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/app_provider.dart';
import '../games/common/game_intro_screen.dart';
import '../games/memory_match/memory_match_screen.dart';
import '../games/pattern_path/pattern_path_screen.dart';
import '../games/focus_finder/focus_finder_screen.dart';

class PatientHomeTab extends StatelessWidget {
  const PatientHomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    // Get colors from theme
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          context.read<AppProvider>().loadProgress();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Text
            Consumer<AppProvider>(
              builder: (context, appProvider, child) {
                final name = appProvider.userName ?? 'Ramesh';
                return Text(
                  'Good morning, $name! 👋',
                  style: theme.textTheme.displayLarge?.copyWith(fontSize: 26),
                );
              }
            ),
            const SizedBox(height: 8),
            Text(
              "Let's complete your tasks for today.",
              style: theme.textTheme.bodyMedium?.copyWith(fontSize: 16),
            ),
            
            const SizedBox(height: 40),
            
            // Tasks Section
            Text(
              "TODAY'S TASKS",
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
                    builder: (context) => const GameIntroScreen(
                      title: 'Memory Game',
                      description: 'Remember the objects\nand answer the questions.',
                      challengeCount: 10,
                      icon: Icons.psychology,
                      gameWidget: MemoryMatchScreen(),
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
                    icon: Icons.psychology,
                    iconBgColor: Colors.pink.shade50,
                    iconColor: Colors.pink.shade300,
                    title: 'Memory Game',
                    subtitle: 'Match all pairs',
                    statusWidget: isStarted 
                      ? Row(
                          children: [
                            Icon(Icons.play_circle_fill, size: 16, color: primaryColor),
                            const SizedBox(width: 6),
                            Text('Plays Today: ${todaySessions.length}', style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor, fontSize: 12)),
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
            
            const SizedBox(height: 16),
            
            // Task Card 2: Focus Finder
            InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const GameIntroScreen(
                      title: 'Focus Finder',
                      description: 'Spot the odd one out\nas fast as you can.',
                      challengeCount: 1,
                      icon: Icons.center_focus_strong,
                      gameWidget: FocusFinderScreen(),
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
                    icon: Icons.center_focus_strong,
                    iconBgColor: Colors.purple.shade50,
                    iconColor: primaryColor,
                    title: 'Focus Finder',
                    subtitle: 'Spot the difference',
                    statusWidget: isStarted 
                      ? Row(
                          children: [
                            Icon(Icons.play_circle_fill, size: 16, color: primaryColor),
                            const SizedBox(width: 6),
                            Text('Plays Today: ${todaySessions.length}', style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor, fontSize: 12)),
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
            
            const SizedBox(height: 16),
            
            // Task Card 3: Pattern Game
            InkWell(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const GameIntroScreen(
                      title: 'Pattern Path',
                      description: 'Memorize the path\nand repeat it.',
                      challengeCount: 1,
                      icon: Icons.extension,
                      gameWidget: PatternPathScreen(),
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
                    icon: Icons.extension,
                    iconBgColor: Colors.green.shade50,
                    iconColor: Colors.green,
                    title: 'Pattern Path',
                    subtitle: 'Memorize the path',
                    statusWidget: isCompleted
                      ? Row(
                          children: [
                            Icon(Icons.play_circle_fill, size: 16, color: Colors.green.shade700),
                            const SizedBox(width: 6),
                            Text('Plays Today: ${todaySessions.length}', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green.shade700, fontSize: 12)),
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
    required Color iconBgColor,
    required Color iconColor,
    required String title,
    required String subtitle,
    required Widget statusWidget,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: isDark ? null : [
          BoxShadow(
            color: Colors.grey.withOpacity(0.06),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
        border: isDark ? Border.all(color: Colors.white12) : Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isDark ? iconColor.withOpacity(0.2) : iconBgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: theme.textTheme.titleLarge?.color)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(color: isDark ? Colors.white54 : Colors.grey.shade600, fontSize: 12)),
                const SizedBox(height: 10),
                statusWidget,
              ],
            ),
          ),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right, color: isDark ? Colors.white38 : Colors.grey.shade400, size: 24),
        ],
      ),
    );
  }
}
