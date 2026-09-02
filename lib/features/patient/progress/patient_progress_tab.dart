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

        return RefreshIndicator(
          onRefresh: () async {
            context.read<AppProvider>().loadProgress();
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(24.0),
            children: [
              Text('Analytics', style: Theme.of(context).textTheme.displayLarge),
              const SizedBox(height: 24),
              
              // 1. Overall Summary Cards
              _buildOverallSummary(context, totalGames, overallAccuracy, overallCogScore),
              const SizedBox(height: 32),
              
              // 2. Game-wise Analytics
              Text('Game Performance', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              ...gameMap.entries.map((entry) => _buildGameAnalyticsCard(context, entry.key, entry.value)),
              
              const SizedBox(height: 32),
              
              // 3. Recent Activity
              Text('Recent Activity', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              ...history.take(5).map((session) => _buildRecentActivityCard(context, session)),
            ],
          ),
        );
      },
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
    
    String gameName = 'Game';
    IconData gameIcon = Icons.gamepad;
    Color color = Colors.orange;
    
    if (gameId.contains('memory')) { gameName = 'Memory Match'; gameIcon = Icons.psychology; color = Colors.pink; }
    else if (gameId.contains('pattern')) { gameName = 'Pattern Path'; gameIcon = Icons.extension; color = Colors.green; }
    else if (gameId.contains('matching') || gameId.contains('focus')) { gameName = 'Focus Finder'; gameIcon = Icons.center_focus_strong; color = Colors.purple; }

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
              Text('${sessions.length} Plays', style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMetric('Avg Accuracy', '${avgAcc.toStringAsFixed(0)}%'),
              Container(width: 1, height: 30, color: Colors.grey.shade300),
              _buildMetric('Avg Time', '${avgTime.toStringAsFixed(1)}s'),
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

  Widget _buildRecentActivityCard(BuildContext context, GameSession session) {
    final dateStr = DateFormat('MMM d, h:mm a').format(session.timestamp);
    final isGood = session.accuracyPercentage >= 80;
    
    String gameName = 'Game';
    IconData gameIcon = Icons.gamepad;
    if (session.gameId.contains('memory')) { gameName = 'Memory Match'; gameIcon = Icons.psychology; }
    else if (session.gameId.contains('pattern')) { gameName = 'Pattern Path'; gameIcon = Icons.extension; }
    else if (session.gameId.contains('focus')) { gameName = 'Focus Finder'; gameIcon = Icons.center_focus_strong; }
    
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.grey.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
      child: ListTile(
        leading: Icon(gameIcon, color: Theme.of(context).primaryColor),
        title: Text(gameName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        subtitle: Text('$dateStr • Score: ${session.accuracyPercentage}%', style: const TextStyle(fontSize: 12)),
        trailing: Icon(isGood ? Icons.thumb_up : Icons.trending_up, color: isGood ? Colors.green : Colors.orange, size: 20),
      ),
    );
  }
}
