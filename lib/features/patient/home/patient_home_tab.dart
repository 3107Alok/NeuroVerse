import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/app_provider.dart';
import '../../../../data/local/hive_service.dart' as app_hive;
import '../../../../core/widgets/active_days_dialog.dart';
import '../games/common/game_intro_screen.dart';
import '../games/common/ner_illustrations.dart';
import '../games/common/daily_thought_card.dart';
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
          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 16.0),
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
                  // Dynamic Warm Greeting Header with North-East Landscape Art
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1B2E27) : const Color(0xFFE8F5ED),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isDark ? const Color(0xFF2E4C3E) : const Color(0xFFC8E6C9),
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _NerHeaderLandscapePainter(isDark: isDark),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Icon(
                                                icon,
                                                color: const Color(0xFFE65100),
                                                size: 18,
                                              ),
                                              const SizedBox(width: 6),
                                              Text(
                                                '$greeting,',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: isDark ? Colors.white70 : const Color(0xFF2E7D32),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '$name!',
                                            style: TextStyle(
                                              fontSize: 23,
                                              fontWeight: FontWeight.bold,
                                              color: isDark ? Colors.white : const Color(0xFF1B3B36),
                                              letterSpacing: -0.3,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    const NerScriptBadge(
                                      text: 'Small Steps\nBrighter Days',
                                      hasHeart: false,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  subtitle,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: isDark ? Colors.white60 : const Color(0xFF4A6B63),
                                    height: 1.25,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Today's Goal Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.03),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFE8F5E9),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.eco_rounded, size: 16, color: Color(0xFF2E7D32)),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  "Today's Goal",
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? Colors.white70 : const Color(0xFF2C3E50),
                                  ),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                              decoration: BoxDecoration(
                                color: completedTasks == 3
                                    ? const Color(0xFFE8F5E9)
                                    : (isDark ? Colors.white12 : const Color(0xFFF1F5F9)),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (completedTasks == 3) ...[
                                    const Icon(Icons.check_circle_rounded, size: 13, color: Color(0xFF2E7D32)),
                                    const SizedBox(width: 4),
                                  ],
                                  Text(
                                    completedTasks == 3 ? 'Completed' : '$completedTasks / 3',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: completedTasks == 3
                                          ? const Color(0xFF2E7D32)
                                          : (isDark ? Colors.white70 : const Color(0xFF475569)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '$completedTasks of 3 exercises completed',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : const Color(0xFF1B3B36),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          completedTasks == 3
                              ? "Wonderful job! You've achieved your full training goal for today."
                              : 'Keep going! Just ${3 - completedTasks} more to reach today\'s milestone.',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: completedTasks == 3 ? const Color(0xFF2E7D32) : (isDark ? Colors.white60 : Colors.grey.shade600),
                            fontWeight: completedTasks == 3 ? FontWeight.w500 : FontWeight.normal,
                          ),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: completedTasks / 3.0,
                            backgroundColor: isDark ? Colors.white12 : const Color(0xFFE8F5E9),
                            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2E7D32)),
                            minHeight: 7,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // Quick Stats Glance (Streak & Accuracy)
                  Row(
                    children: [
                      // Streak Tile (Clickable to open active days dialog)
                      Expanded(
                        child: InkWell(
                          onTap: () => showActiveDaysDialog(context, streak, appProvider.gameHistory),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                            decoration: BoxDecoration(
                              color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFFFF7ED),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isDark ? Colors.orange.withValues(alpha: 0.3) : const Color(0xFFFFE4CE),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFFFEDD5),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.local_fire_department_rounded,
                                    color: Color(0xFFEA580C),
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '$streak Days',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: isDark ? Colors.white : const Color(0xFF9A3412),
                                        ),
                                      ),
                                      const SizedBox(height: 1),
                                      Text(
                                        'Daily Streak 🔥',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w500,
                                          color: isDark ? Colors.white60 : const Color(0xFFC2410C),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Today's Accuracy Tile
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isDark ? const Color(0xFF00796B).withValues(alpha: 0.3) : const Color(0xFFDCFCE7),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFDCFCE7),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.verified_rounded,
                                  color: Color(0xFF16A34A),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      todaySessions.isNotEmpty ? '$todayAvgAcc%' : '---',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: isDark ? Colors.white : const Color(0xFF166534),
                                      ),
                                    ),
                                    const SizedBox(height: 1),
                                    Text(
                                      "Today's Acc",
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: isDark ? Colors.white60 : const Color(0xFF15803D),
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

                  const SizedBox(height: 20),

                  // Daily Tasks Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.spa_rounded, size: 18, color: Color(0xFF2E7D32)),
                          const SizedBox(width: 6),
                          Text(
                            "TODAY'S EXERCISES",
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.8,
                              fontSize: 13.5,
                              color: isDark ? Colors.white70 : const Color(0xFF1B3B36),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E7D32).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$completedTasks/3 Active',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2E7D32),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Task Card 1: Memory Match
                  Consumer<AppProvider>(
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
                        visual: GameHubVisual.memoryMatch,
                        title: 'Memory Match',
                        subtitle: 'Match all pairs • Visual Memory',
                        level: mmLevel,
                        cardBg: const Color(0xFFFFF5F7),
                        borderColor: const Color(0xFFFED7E2),
                        accentColor: const Color(0xFFD81B60),
                        statusWidget: _buildStatusWidget(isDark, isStarted, todaySessions.length, progress),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => GameIntroScreen(
                                title: 'Memory Match',
                                description: 'Match pairs of nature & tea garden symbols hidden behind tiles.',
                                challengeCount: 2 + (mmLevel - 1),
                                icon: Icons.psychology_rounded,
                                themeTag: '🌿 Assam Tea Estates Edition',
                                visual: GameHubVisual.memoryMatch,
                                gameWidget: MemoryMatchScreen(difficulty: mmLevel),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // Task Card 2: Focus Finder
                  Consumer<AppProvider>(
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
                        visual: GameHubVisual.focusFinder,
                        title: 'Focus Finder',
                        subtitle: 'Spot the difference • Attention & Speed',
                        level: ffLevel,
                        cardBg: const Color(0xFFFFFBEB),
                        borderColor: const Color(0xFFFDE68A),
                        accentColor: const Color(0xFFD97706),
                        statusWidget: _buildStatusWidget(isDark, isStarted, todaySessions.length, progress),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => GameIntroScreen(
                                title: 'Focus Finder',
                                description: 'Spot the unique wildlife symbol amidst the Kaziranga grassland.',
                                challengeCount: 1,
                                icon: Icons.center_focus_strong_rounded,
                                themeTag: '🦏 Kaziranga Safari Focus',
                                visual: GameHubVisual.focusFinder,
                                gameWidget: FocusFinderScreen(difficulty: ffLevel),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 12),

                  // Task Card 3: Pattern Path
                  Consumer<AppProvider>(
                    builder: (context, provider, child) {
                      final now = DateTime.now();
                      final todaySessions = provider.gameHistory.where((s) =>
                        s.gameId == 'pattern_path' &&
                        s.timestamp.year == now.year && s.timestamp.month == now.month && s.timestamp.day == now.day
                      ).toList();
                      final isStarted = todaySessions.isNotEmpty;
                      final progress = isStarted ? todaySessions.first.accuracyPercentage / 100.0 : 0.0;

                      return _buildTaskCard(
                        context: context,
                        visual: GameHubVisual.patternPath,
                        title: 'Pattern Path',
                        subtitle: 'Memorize the path • Sequential Logic',
                        level: ppLevel,
                        cardBg: const Color(0xFFF0FDF4),
                        borderColor: const Color(0xFFBBF7D0),
                        accentColor: const Color(0xFF16A34A),
                        statusWidget: _buildStatusWidget(isDark, isStarted, todaySessions.length, progress),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => GameIntroScreen(
                                title: 'Pattern Path',
                                description: 'Memorize the stones and trace the sacred root bridge trail.',
                                challengeCount: 2 + ppLevel,
                                icon: Icons.extension_rounded,
                                themeTag: '🌱 Living Root Bridge Trail (Meghalaya)',
                                visual: GameHubVisual.patternPath,
                                gameWidget: PatternPathScreen(difficulty: ppLevel),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),

                  const SizedBox(height: 20),

                  // Positive Calming Thought Card
                  DailyThoughtCard(page: DailyThoughtPage.home, isDark: isDark),
                  const SizedBox(height: 16),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStatusWidget(bool isDark, bool isStarted, int playsCount, double progress) {
    if (isStarted) {
      return Row(
        children: [
          const Icon(Icons.play_circle_fill, size: 15, color: Color(0xFF2E7D32)),
          const SizedBox(width: 5),
          Text(
            'Plays: $playsCount',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF2E7D32),
              fontSize: 11.5,
            ),
          ),
          const Spacer(),
          Text(
            'Best: ${(progress * 100).toInt()}%',
            style: TextStyle(
              color: isDark ? Colors.white60 : Colors.grey.shade600,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      );
    } else {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        decoration: BoxDecoration(
          color: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          'Not started yet',
          style: TextStyle(
            fontSize: 11.5,
            color: isDark ? Colors.white60 : const Color(0xFF64748B),
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }
  }

  Widget _buildTaskCard({
    required BuildContext context,
    required GameHubVisual visual,
    required String title,
    required String subtitle,
    required int level,
    required Color cardBg,
    required Color borderColor,
    required Color accentColor,
    required Widget statusWidget,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 60,
                height: 60,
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
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16.5,
                              color: isDark ? Colors.white : const Color(0xFF1B3B36),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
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
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: isDark ? Colors.white60 : const Color(0xFF5A6E68),
                        fontSize: 12.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    statusWidget,
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Icon(
                Icons.chevron_right_rounded,
                color: isDark ? Colors.white38 : Colors.grey.shade400,
                size: 24,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NerHeaderLandscapePainter extends CustomPainter {
  final bool isDark;
  const _NerHeaderLandscapePainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Distant soft blue/green hills in header
    final hillPath = Path()
      ..moveTo(0, h * 0.75)
      ..quadraticBezierTo(w * 0.35, h * 0.42, w * 0.70, h * 0.68)
      ..quadraticBezierTo(w * 0.88, h * 0.52, w, h * 0.62)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final hillPaint = Paint()
      ..color = isDark
          ? const Color(0xFF263238).withValues(alpha: 0.35)
          : const Color(0xFFC8E6C9).withValues(alpha: 0.45)
      ..style = PaintingStyle.fill;
    canvas.drawPath(hillPath, hillPaint);

    // Foreground soft undulating tea slopes
    final teaSlope = Path()
      ..moveTo(0, h * 0.88)
      ..quadraticBezierTo(w * 0.45, h * 0.72, w, h * 0.84)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    final teaPaint = Paint()
      ..color = isDark
          ? const Color(0xFF1B2E24).withValues(alpha: 0.35)
          : const Color(0xFFA5D6A7).withValues(alpha: 0.40)
      ..style = PaintingStyle.fill;
    canvas.drawPath(teaSlope, teaPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
