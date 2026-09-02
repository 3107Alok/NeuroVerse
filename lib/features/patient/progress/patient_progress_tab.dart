import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/app_provider.dart';
import 'package:intl/intl.dart';
import '../../../../core/models/game_session.dart';

class PatientProgressTab extends StatelessWidget {
  const PatientProgressTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        final history = provider.gameHistory;
        
        if (history.isEmpty) {
          return RefreshIndicator(
            onRefresh: () async {
              context.read<AppProvider>().loadProgress();
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24.0),
              children: [
                Text('Analytics', style: Theme.of(context).textTheme.displayLarge),
                const SizedBox(height: 48),
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.insert_chart_outlined, size: 80, color: Colors.grey.shade300),
                      const SizedBox(height: 16),
                      Text('No Progress Yet', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
                      const SizedBox(height: 8),
                      Text('Play some games to see your analytics!', style: TextStyle(fontSize: 16, color: Colors.grey.shade500)),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        // --- Aggregation Logic ---
        int totalGames = history.length;
        double overallAccuracy = history.map((s) => s.accuracyPercentage).reduce((a, b) => a + b) / totalGames;
        double overallCogScore = 0;
        int cogCount = 0;
        for (var s in history) {
          if (s.cognitiveScore != null && s.cognitiveScore! > 0) {
            overallCogScore += s.cognitiveScore!;
            cogCount++;
          }
        }
        if (cogCount > 0) overallCogScore /= cogCount;

        // Game specific stats
        Map<String, List<GameSession>> gameMap = {};
        for (var s in history) {
          if (!gameMap.containsKey(s.gameId)) {
            gameMap[s.gameId] = [];
          }
          gameMap[s.gameId]!.add(s);
        }

        // Daily specific stats (Group by Date)
        Map<String, List<GameSession>> dailyMap = {};
        for (var s in history) {
          final dateKey = DateFormat('yyyy-MM-dd').format(s.timestamp);
          dailyMap.putIfAbsent(dateKey, () => []).add(s);
        }

        final streakCount = _calculateStreak(history);

        return RefreshIndicator(
          onRefresh: () async {
            context.read<AppProvider>().loadProgress();
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24.0),
            children: [
              Text('Analytics', style: Theme.of(context).textTheme.displayLarge),
              const SizedBox(height: 18),

              // 1. Streak Card
              _buildStreakCard(context, streakCount),
              const SizedBox(height: 20),
              
              // 2. Overall Summary Cards
              _buildOverallSummary(context, totalGames, overallAccuracy, overallCogScore),
              const SizedBox(height: 32),
              
              // 3. Daily Level & Game Tracking
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Daily Level Tracking', style: Theme.of(context).textTheme.titleLarge),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Daily Reset Active',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Track which levels you conquered each day.',
                style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
              ),
              const SizedBox(height: 16),
              ...dailyMap.entries.take(7).map((entry) => _buildDailyTrackingCard(context, entry.key, entry.value)),
              
              const SizedBox(height: 24),

              // 4. Game-wise Analytics
              Text('Game Performance', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              ...gameMap.entries.map((entry) => _buildGameAnalyticsCard(context, entry.key, entry.value)),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDailyTrackingCard(BuildContext context, String dateKey, List<GameSession> daySessions) {
    final firstDate = daySessions.first.timestamp;
    final now = DateTime.now();
    String displayDate;
    if (firstDate.year == now.year && firstDate.month == now.month && firstDate.day == now.day) {
      displayDate = 'Today (${DateFormat('MMM d').format(firstDate)})';
    } else if (firstDate.year == now.year && firstDate.month == now.month && firstDate.day == now.day - 1) {
      displayDate = 'Yesterday (${DateFormat('MMM d').format(firstDate)})';
    } else {
      displayDate = DateFormat('EEE, MMM d, yyyy').format(firstDate);
    }

    // Group by game for this day
    Map<String, List<GameSession>> gameInDay = {};
    for (var s in daySessions) {
      gameInDay.putIfAbsent(s.gameId, () => []).add(s);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.08), blurRadius: 8, offset: const Offset(0, 3)),
        ],
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.06),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 15, color: Theme.of(context).primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      displayDate,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${daySessions.length} ${daySessions.length == 1 ? "Play" : "Plays"}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Game items in this day
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Column(
              children: gameInDay.entries.map((entry) {
                final gId = entry.key;
                final gSessions = entry.value;
                final maxLevel = gSessions.map((s) => s.difficultyLevel).reduce((a, b) => a > b ? a : b);
                final bestAcc = gSessions.map((s) => s.accuracyPercentage).reduce((a, b) => a > b ? a : b);

                String gName = 'Game';
                IconData gIcon = Icons.gamepad;
                Color gColor = Colors.orange;
                if (gId.contains('memory_match')) { gName = 'Memory Match'; gIcon = Icons.psychology; gColor = Colors.purple; }
                else if (gId.contains('pattern')) { gName = 'Pattern Path'; gIcon = Icons.extension; gColor = Colors.orange; }
                else if (gId.contains('focus')) { gName = 'Focus Finder'; gIcon = Icons.center_focus_strong; gColor = Colors.red; }
                else if (gId.contains('recall')) { gName = 'Memory Recall'; gIcon = Icons.psychology_alt; gColor = Colors.teal; }

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: gColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(gIcon, size: 18, color: gColor),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(gName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                            const SizedBox(height: 2),
                            Text(
                              'Best Accuracy: $bestAcc%',
                              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: gColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: gColor.withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.military_tech, size: 15, color: gColor),
                            const SizedBox(width: 3),
                            Text(
                              'Max Lvl $maxLevel',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: gColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverallSummary(BuildContext context, int total, double avgAcc, double avgCog) {
    return Row(
      children: [
        Expanded(
          child: _buildSummaryBox(context, 'Total Games', total.toString(), Icons.videogame_asset, Colors.blue),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSummaryBox(context, 'Avg Accuracy', '${avgAcc.toStringAsFixed(0)}%', Icons.check_circle, Colors.green),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildSummaryBox(context, 'Cognitive Score', avgCog.toStringAsFixed(1), Icons.psychology, Colors.purple),
        ),
      ],
    );
  }

  Widget _buildSummaryBox(BuildContext context, String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(title, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: Colors.black87, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildGameAnalyticsCard(BuildContext context, String gameId, List<GameSession> sessions) {
    double avgAcc = sessions.map((s) => s.accuracyPercentage).reduce((a, b) => a + b) / sessions.length;
    double avgTime = sessions.map((s) => s.completionTimeSeconds).reduce((a, b) => a + b) / sessions.length;
    int maxLevel = sessions.map((s) => s.difficultyLevel).reduce((a, b) => a > b ? a : b);
    
    String gameName = 'Game';
    IconData gameIcon = Icons.gamepad;
    Color color = Colors.orange;
    
    if (gameId.contains('memory_match')) { gameName = 'Memory Match'; gameIcon = Icons.psychology; color = Colors.purple; }
    else if (gameId.contains('pattern')) { gameName = 'Pattern Path'; gameIcon = Icons.extension; color = Colors.orange; }
    else if (gameId.contains('focus')) { gameName = 'Focus Finder'; gameIcon = Icons.center_focus_strong; color = Colors.red; }
    else if (gameId.contains('recall')) { gameName = 'Memory Recall'; gameIcon = Icons.psychology_alt; color = Colors.teal; }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.grey.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                child: Icon(gameIcon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(gameName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Best: Lvl $maxLevel',
                  style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMetric('Avg Accuracy', '${avgAcc.toStringAsFixed(0)}%'),
              Container(width: 1, height: 30, color: Colors.grey.shade300),
              _buildMetric('Avg Time', '${avgTime.toStringAsFixed(1)}s'),
              Container(width: 1, height: 30, color: Colors.grey.shade300),
              _buildMetric('Total Plays', '${sessions.length}'),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: avgAcc / 100.0,
              backgroundColor: Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(color),
              minHeight: 6,
            ),
          )
        ],
      ),
    );
  }

  Widget _buildMetric(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      ],
    );
  }

  Widget _buildStreakCard(BuildContext context, int streak) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6F00), Color(0xFFFF8F00), Color(0xFFFFB300)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.3),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.25),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.local_fire_department_rounded, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '$streak Day${streak == 1 ? "" : "s"} Streak!',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text('🔥', style: TextStyle(fontSize: 18)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  streak > 0 
                      ? 'Awesome dedication! Keep playing daily.' 
                      : 'Play today\'s games to build your streak!',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.92),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              '$streak 🔥',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Color(0xFFFF6F00),
              ),
            ),
          ),
        ],
      ),
    );
  }

  int _calculateStreak(List<GameSession> history) {
    if (history.isEmpty) return 0;
    
    // Extract unique dates in yyyy-MM-dd format
    final dateSet = <String>{};
    for (var s in history) {
      dateSet.add(DateFormat('yyyy-MM-dd').format(s.timestamp));
    }
    
    final sortedDates = dateSet.map((d) => DateTime.parse(d)).toList()
      ..sort((a, b) => b.compareTo(a));

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final latestDate = sortedDates.first;
    final latestDay = DateTime(latestDate.year, latestDate.month, latestDate.day);
    
    // If user hasn't played today or yesterday, streak is 0
    if (latestDay.isBefore(yesterday)) {
      return 0;
    }

    int streak = 1;
    DateTime currentCheck = latestDay;

    for (int i = 1; i < sortedDates.length; i++) {
      final prevDate = sortedDates[i];
      final prevDay = DateTime(prevDate.year, prevDate.month, prevDate.day);
      if (currentCheck.difference(prevDay).inDays == 1) {
        streak++;
        currentCheck = prevDay;
      } else {
        break;
      }
    }

    return streak;
  }
}
