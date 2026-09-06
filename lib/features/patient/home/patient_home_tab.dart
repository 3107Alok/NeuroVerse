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
import '../../../../core/localization/app_translations.dart';

class PatientHomeTab extends StatelessWidget {
  const PatientHomeTab({super.key});

  String _getGreeting(BuildContext context) {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return context.tr('greeting_morning');
    } else if (hour >= 12 && hour < 17) {
      return context.tr('greeting_afternoon');
    } else if (hour >= 17 && hour < 21) {
      return context.tr('greeting_evening');
    } else {
      return context.tr('greeting_night');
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

  String _getGreetingSubtitle(BuildContext context) {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return context.tr('subtitle_morning');
    } else if (hour >= 12 && hour < 17) {
      return context.tr('subtitle_afternoon');
    } else if (hour >= 17 && hour < 21) {
      return context.tr('subtitle_evening');
    } else {
      return context.tr('subtitle_night');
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
              final greeting = _getGreeting(context);
              final icon = _getGreetingIcon();
              final subtitle = _getGreetingSubtitle(context);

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
                  // Dynamic Warm Greeting Header with North-East Landscape Art and Botanical Leaf Accent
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
                            child: AnimatedNerLandscape(
                              isDark: isDark,
                              duration: const Duration(seconds: 14),
                            ),
                          ),
                          // Decorative green botanical leaf illustration on the right side
                          Positioned(
                            right: 18,
                            bottom: 8,
                            child: IgnorePointer(
                              child: _GreetingLeafIllustration(
                                isDark: isDark,
                                width: 46,
                                height: 68,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                            child: Row(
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
                                // Reserve breathing room for the botanical leaf illustration on the right
                                const SizedBox(width: 48),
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
                            Expanded(
                              child: Row(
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
                                  Flexible(
                                    child: Text(
                                      context.tr('todays_goal'),
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.bold,
                                        color: isDark ? Colors.white70 : const Color(0xFF2C3E50),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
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
                                    completedTasks == 3 ? context.tr('completed') : '$completedTasks / 3',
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
                          context.tr('exercises_completed_fmt', params: {'completed': '$completedTasks', 'total': '3'}),
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : const Color(0xFF1B3B36),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          completedTasks == 3
                              ? context.tr('goal_achieved')
                              : context.tr('goal_remaining', params: {'remaining': '${3 - completedTasks}'}),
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
                                        context.tr('streak_days_fmt', params: {'days': '$streak'}),
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: isDark ? Colors.white : const Color(0xFF9A3412),
                                        ),
                                      ),
                                      const SizedBox(height: 1),
                                      Text(
                                        context.tr('daily_streak_title'),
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
                                      context.tr('todays_acc'),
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
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.spa_rounded, size: 18, color: Color(0xFF2E7D32)),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                context.tr('todays_exercises'),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.8,
                                  fontSize: 13.5,
                                  color: isDark ? Colors.white70 : const Color(0xFF1B3B36),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E7D32).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          context.tr('active_tasks_fmt', params: {'completed': '$completedTasks', 'total': '3'}),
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
                        title: context.tr('memory_match'),
                        subtitle: context.tr('memory_match_sub'),
                        level: mmLevel,
                        cardBg: const Color(0xFFFFF5F7),
                        borderColor: const Color(0xFFFED7E2),
                        accentColor: const Color(0xFFD81B60),
                        statusWidget: _buildStatusWidget(context, isDark, isStarted, todaySessions.length, progress),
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
                        title: context.tr('focus_finder'),
                        subtitle: context.tr('focus_finder_sub').split('•').first.trim(),
                        level: ffLevel,
                        cardBg: const Color(0xFFFFFBEB),
                        borderColor: const Color(0xFFFDE68A),
                        accentColor: const Color(0xFFD97706),
                        statusWidget: _buildStatusWidget(context, isDark, isStarted, todaySessions.length, progress),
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
                        title: context.tr('pattern_path'),
                        subtitle: context.tr('pattern_path_sub'),
                        level: ppLevel,
                        cardBg: const Color(0xFFF0FDF4),
                        borderColor: const Color(0xFFBBF7D0),
                        accentColor: const Color(0xFF16A34A),
                        statusWidget: _buildStatusWidget(context, isDark, isStarted, todaySessions.length, progress),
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

  Widget _buildStatusWidget(BuildContext context, bool isDark, bool isStarted, int playsCount, double progress) {
    if (isStarted) {
      return Row(
        children: [
          const Icon(Icons.play_circle_fill, size: 15, color: Color(0xFF2E7D32)),
          const SizedBox(width: 5),
          Text(
            context.tr('plays_fmt', params: {'count': '$playsCount'}),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF2E7D32),
              fontSize: 11.5,
            ),
          ),
          const Spacer(),
          Text(
            context.tr('best_acc_fmt', params: {'acc': '${(progress * 100).toInt()}'}),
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
          context.tr('not_started_yet'),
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
                            context.tr('level_fmt', params: {'level': '$level'}),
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
                        fontSize: 11.8,
                        height: 1.25,
                      ),
                      maxLines: 2,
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

/// Decorative natural-green botanical leaf illustration displayed on the
/// right side of the Wish/Greeting card on the Patient Home page.
///
/// Designed to match the soft, organic North-East botanical style of the
/// reference design: a slender curving stem with 5 naturally-spaced,
/// softly-shaded leaves that blend into the card's landscape background.
class _GreetingLeafIllustration extends StatelessWidget {
  final bool isDark;
  final double width;
  final double height;

  const _GreetingLeafIllustration({
    required this.isDark,
    this.width = 46,
    this.height = 68,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: CustomPaint(
        painter: _GreetingLeafPainter(isDark: isDark),
      ),
    );
  }
}

class _GreetingLeafPainter extends CustomPainter {
  final bool isDark;
  _GreetingLeafPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Soft ambient watercolor glow behind the sprig to blend into the card background
    final glowCenter = Offset(w * 0.52, h * 0.46);
    final glowRadius = w * 0.88;
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          (isDark ? const Color(0xFF43A047) : const Color(0xFF81C784))
              .withValues(alpha: isDark ? 0.14 : 0.20),
          (isDark ? const Color(0xFF2E7D32) : const Color(0xFFA5D6A7))
              .withValues(alpha: isDark ? 0.05 : 0.08),
          Colors.transparent,
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: glowCenter, radius: glowRadius));

    canvas.drawCircle(glowCenter, glowRadius, glowPaint);

    // 2. Slender, organic stem curving gracefully upward
    final stemColor = isDark
        ? const Color(0xFF66BB6A).withValues(alpha: 0.82)
        : const Color(0xFF2E7D32).withValues(alpha: 0.88);

    final stemPaint = Paint()
      ..color = stemColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;

    final stemPath = Path();
    stemPath.moveTo(w * 0.58, h * 0.98);
    stemPath.cubicTo(
      w * 0.53, h * 0.70,
      w * 0.46, h * 0.40,
      w * 0.44, h * 0.16,
    );
    canvas.drawPath(stemPath, stemPaint);

    // Color tones for soft natural depth (deeper at base, fresher towards apex)
    final deepGreen = isDark ? const Color(0xFF2E7D32) : const Color(0xFF1B5E20);
    final midGreen = isDark ? const Color(0xFF388E3C) : const Color(0xFF2E7D32);
    final freshGreen = isDark ? const Color(0xFF4CAF50) : const Color(0xFF388E3C);
    final tipGreen = isDark ? const Color(0xFF81C784) : const Color(0xFF4CAF50);

    // 3. Exactly 5 naturally spaced leaves matching the reference photo

    // Lower pair (Pair 1)
    _drawBotanicalLeaf(
      canvas,
      origin: Offset(w * 0.52, h * 0.65),
      angle: -0.92, // ~53° left-up
      length: 19.5,
      width: 9.0,
      baseColor: deepGreen.withValues(alpha: isDark ? 0.85 : 0.88),
      tipColor: midGreen.withValues(alpha: isDark ? 0.90 : 0.92),
    );
    _drawBotanicalLeaf(
      canvas,
      origin: Offset(w * 0.54, h * 0.61),
      angle: 0.80, // ~46° right-up
      length: 19.5,
      width: 9.0,
      baseColor: deepGreen.withValues(alpha: isDark ? 0.85 : 0.88),
      tipColor: midGreen.withValues(alpha: isDark ? 0.90 : 0.92),
    );

    // Upper pair (Pair 2)
    _drawBotanicalLeaf(
      canvas,
      origin: Offset(w * 0.47, h * 0.40),
      angle: -0.80, // ~46° left-up
      length: 18.0,
      width: 8.5,
      baseColor: midGreen.withValues(alpha: isDark ? 0.88 : 0.90),
      tipColor: freshGreen.withValues(alpha: isDark ? 0.92 : 0.94),
    );
    _drawBotanicalLeaf(
      canvas,
      origin: Offset(w * 0.49, h * 0.36),
      angle: 0.72, // ~41° right-up
      length: 18.0,
      width: 8.5,
      baseColor: midGreen.withValues(alpha: isDark ? 0.88 : 0.90),
      tipColor: freshGreen.withValues(alpha: isDark ? 0.92 : 0.94),
    );

    // Terminal leaf at apex
    _drawBotanicalLeaf(
      canvas,
      origin: Offset(w * 0.44, h * 0.16),
      angle: -0.10, // ~6° natural slight tilt
      length: 16.5,
      width: 7.5,
      baseColor: freshGreen.withValues(alpha: isDark ? 0.90 : 0.92),
      tipColor: tipGreen.withValues(alpha: isDark ? 0.95 : 0.96),
    );
  }

  void _drawBotanicalLeaf(
    Canvas canvas, {
    required Offset origin,
    required double angle,
    required double length,
    required double width,
    required Color baseColor,
    required Color tipColor,
  }) {
    canvas.save();
    canvas.translate(origin.dx, origin.dy);
    canvas.rotate(angle);

    final leafPath = Path();
    leafPath.moveTo(0, 0);
    // Smooth natural botanical contour tapering to a soft pointed tip
    leafPath.cubicTo(
      width * 0.88, -length * 0.28,
      width * 0.80, -length * 0.72,
      0, -length,
    );
    leafPath.cubicTo(
      -width * 0.80, -length * 0.72,
      -width * 0.88, -length * 0.28,
      0, 0,
    );

    // Subtle natural directional gradient along the leaf
    final gradient = LinearGradient(
      begin: Alignment.bottomCenter,
      end: Alignment.topCenter,
      colors: [baseColor, tipColor],
    );

    final leafPaint = Paint()
      ..shader = gradient.createShader(Rect.fromLTWH(-width, -length, width * 2, length))
      ..style = PaintingStyle.fill;

    canvas.drawPath(leafPath, leafPaint);

    // Delicate, translucent midrib line for gentle organic depth
    final veinColor = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.white.withValues(alpha: 0.18);
    final veinPaint = Paint()
      ..color = veinColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.65
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(const Offset(0, -1), Offset(0, -length * 0.70), veinPaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GreetingLeafPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
