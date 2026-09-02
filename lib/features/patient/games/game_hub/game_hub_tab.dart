import 'package:flutter/material.dart';
import '../memory_match/memory_match_screen.dart';
import '../pattern_path/pattern_path_screen.dart';
import '../focus_finder/focus_finder_screen.dart';
import '../memory_recall/memory_recall_screen.dart';

class GameHubTab extends StatelessWidget {
  const GameHubTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Games',
            style: Theme.of(context).textTheme.displayLarge,
          ),
          const SizedBox(height: 24),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _buildGameCard(context, 'Memory Match', Icons.grid_view, Colors.purple, const MemoryMatchScreen()),
                _buildGameCard(context, 'Pattern Path', Icons.timeline, Colors.orange, const PatternPathScreen()),
                _buildGameCard(context, 'Focus Finder', Icons.center_focus_strong, Colors.red, const FocusFinderScreen()),
                _buildGameCard(context, 'Memory Recall', Icons.psychology, Colors.teal, const MemoryRecallScreen()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameCard(BuildContext context, String title, IconData icon, Color color, Widget destinationScreen) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (context, animation, secondaryAnimation) => destinationScreen,
              transitionsBuilder: (context, animation, secondaryAnimation, child) {
                return FadeTransition(opacity: animation, child: child);
              },
              transitionDuration: const Duration(milliseconds: 300),
            ),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: [color.withOpacity(0.7), color],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 48, color: Colors.white),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
