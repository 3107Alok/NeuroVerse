import 'package:flutter/material.dart';

class GameIntroScreen extends StatelessWidget {
  final String title;
  final String description;
  final int challengeCount;
  final IconData icon;
  final Widget gameWidget;
  final String? themeTag;
  final String? themeSubtitle;
  final List<String>? howToPlaySteps;

  const GameIntroScreen({
    super.key,
    required this.title,
    required this.description,
    required this.challengeCount,
    required this.icon,
    required this.gameWidget,
    this.themeTag,
    this.themeSubtitle,
    this.howToPlaySteps,
  });

  // Default North-East theme based on title if not passed
  String _resolveThemeTag() {
    if (themeTag != null && themeTag!.isNotEmpty) return themeTag!;
    final t = title.toLowerCase();
    if (t.contains('memory') && t.contains('match')) {
      return '🌿 Assam Tea Estates Edition';
    } else if (t.contains('pattern') || t.contains('path')) {
      return '🌱 Living Root Bridge Trail';
    } else if (t.contains('focus') || t.contains('finder')) {
      return '🦏 Kaziranga Safari Focus';
    } else if (t.contains('recall') || t.contains('word')) {
      return '🏔️ North-East Heritage Echoes';
    }
    return '🌿 North-East Mind Series';
  }

  List<String> _resolveSteps() {
    if (howToPlaySteps != null && howToPlaySteps!.isNotEmpty) return howToPlaySteps!;
    final t = title.toLowerCase();
    if (t.contains('memory') && t.contains('match')) {
      return [
        'Cards will be placed face down on the board.',
        'Tap two cards to flip and reveal their symbols.',
        'Match all identical pairs to finish.',
      ];
    } else if (t.contains('pattern') || t.contains('path')) {
      return [
        'Watch the stones light up along the path.',
        'Remember the sequence carefully.',
        'Tap the stepping stones in the same order.',
      ];
    } else if (t.contains('focus') || t.contains('finder')) {
      return [
        'A field of nature symbols will appear.',
        'Look closely to spot the single unique symbol.',
        'Tap the different symbol to proceed.',
      ];
    } else {
      return [
        'A few heritage words will appear on screen.',
        'Memorize them before the timer runs out.',
        'Select all the correct words you memorized.',
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final resolvedThemeTag = _resolveThemeTag();
    final steps = _resolveSteps();

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF121212) : const Color(0xFFFBF9F5),
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. North-East Thematic Badge
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00796B).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFF00796B).withValues(alpha: 0.25),
                    ),
                  ),
                  child: Text(
                    resolvedThemeTag,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF00796B),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // 2. Hero Icon with Soft Glow
              Center(
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: const Color(0xFF00796B).withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 46,
                    color: const Color(0xFF00796B),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // 3. Title & Description
              Text(
                title,
                style: theme.textTheme.displayLarge?.copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF1E2829),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? Colors.white70 : Colors.grey.shade600,
                  height: 1.35,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 24),

              // 4. Clean "HOW TO PLAY" Steps
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: isDark ? Colors.white12 : Colors.grey.shade200,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'HOW TO PLAY',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.1,
                        color: Color(0xFF00796B),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...steps.asMap().entries.map((entry) {
                      final index = entry.key + 1;
                      final text = entry.value;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$index.',
                              style: const TextStyle(
                                color: Color(0xFF00796B),
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                text,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: isDark ? Colors.white70 : Colors.black87,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // 5. Large Tactile "Start Game" Button
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (context) => gameWidget),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00796B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 2,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.play_arrow_rounded, size: 26),
                    SizedBox(width: 8),
                    Text(
                      'Start Game',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 0.3),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
