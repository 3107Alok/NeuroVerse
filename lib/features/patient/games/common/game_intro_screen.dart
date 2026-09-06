import 'package:flutter/material.dart';
import 'ner_illustrations.dart';
import '../../../../core/localization/app_translations.dart';

class _GameIntroTheme {
  final GameHubVisual visual;
  final Color primaryColor;
  final Color cardBg;
  final Color borderColor;
  final Color badgeBg;
  final Color badgeText;
  final String defaultThemeTag;
  final IconData howToPlayIcon;

  const _GameIntroTheme({
    required this.visual,
    required this.primaryColor,
    required this.cardBg,
    required this.borderColor,
    required this.badgeBg,
    required this.badgeText,
    required this.defaultThemeTag,
    required this.howToPlayIcon,
  });
}

class GameIntroScreen extends StatelessWidget {
  final String title;
  final String description;
  final int challengeCount;
  final IconData icon;
  final Widget gameWidget;
  final String? themeTag;
  final String? themeSubtitle;
  final List<String>? howToPlaySteps;
  final GameHubVisual? visual;

  const GameIntroScreen({
    super.key,
    required this.title,
    required this.description,
    required this.challengeCount,
    this.icon = Icons.psychology_rounded,
    required this.gameWidget,
    this.themeTag,
    this.themeSubtitle,
    this.howToPlaySteps,
    this.visual,
  });

  _GameIntroTheme _resolveGameTheme(bool isDark) {
    final t = title.toLowerCase();
    if (visual == GameHubVisual.memoryMatch || (t.contains('memory') && t.contains('match')) || t.contains('memory game')) {
      return _GameIntroTheme(
        visual: GameHubVisual.memoryMatch,
        primaryColor: const Color(0xFFBE185D), // Kopou orchid rose magenta
        cardBg: isDark ? const Color(0xFF24151C) : const Color(0xFFFFF5F7),
        borderColor: isDark ? const Color(0xFF4A1E2F) : const Color(0xFFFBCFE8),
        badgeBg: isDark ? const Color(0xFF351A25) : const Color(0xFFFCE7F3),
        badgeText: isDark ? const Color(0xFFF48FB1) : const Color(0xFF9D174D),
        defaultThemeTag: '🌸 Assam Tea Estates Edition',
        howToPlayIcon: Icons.filter_vintage_rounded,
      );
    } else if (visual == GameHubVisual.patternPath || t.contains('pattern') || t.contains('path')) {
      return _GameIntroTheme(
        visual: GameHubVisual.patternPath,
        primaryColor: const Color(0xFF2E7D32), // Lush forest / Living Root Green
        cardBg: isDark ? const Color(0xFF142418) : const Color(0xFFF0FDF4),
        borderColor: isDark ? const Color(0xFF1E4826) : const Color(0xFFBBF7D0),
        badgeBg: isDark ? const Color(0xFF1B3821) : const Color(0xFFDCFCE7),
        badgeText: isDark ? const Color(0xFFA5D6A7) : const Color(0xFF166534),
        defaultThemeTag: '🌱 Living Root Bridge Trail (Meghalaya)',
        howToPlayIcon: Icons.park_rounded,
      );
    } else if (visual == GameHubVisual.focusFinder || t.contains('focus') || t.contains('finder')) {
      return _GameIntroTheme(
        visual: GameHubVisual.focusFinder,
        primaryColor: const Color(0xFFD97706), // Kaziranga Amber Gold
        cardBg: isDark ? const Color(0xFF261E12) : const Color(0xFFFFFBEB),
        borderColor: isDark ? const Color(0xFF4E3816) : const Color(0xFFFDE68A),
        badgeBg: isDark ? const Color(0xFF382914) : const Color(0xFFFEF3C7),
        badgeText: isDark ? const Color(0xFFFFD54F) : const Color(0xFF92400E),
        defaultThemeTag: '🦏 Kaziranga Safari Focus',
        howToPlayIcon: Icons.center_focus_strong_rounded,
      );
    } else {
      return _GameIntroTheme(
        visual: GameHubVisual.memoryRecall,
        primaryColor: const Color(0xFF2563EB), // Heritage Azure Blue
        cardBg: isDark ? const Color(0xFF121F2D) : const Color(0xFFF0F7FF),
        borderColor: isDark ? const Color(0xFF1A3B60) : const Color(0xFFBFDBFE),
        badgeBg: isDark ? const Color(0xFF172D45) : const Color(0xFFDBEAFE),
        badgeText: isDark ? const Color(0xFF90CAF9) : const Color(0xFF1E40AF),
        defaultThemeTag: '🏔️ North-East Heritage Echoes',
        howToPlayIcon: Icons.wb_sunny_rounded,
      );
    }
  }

  String _resolveThemeTag(_GameIntroTheme gameTheme) {
    if (themeTag != null && themeTag!.isNotEmpty) return themeTag!;
    return gameTheme.defaultThemeTag;
  }

  List<String> _resolveSteps() {
    if (howToPlaySteps != null && howToPlaySteps!.isNotEmpty) return howToPlaySteps!;
    final t = title.toLowerCase();
    if ((t.contains('memory') && t.contains('match')) || t.contains('memory game')) {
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
    final gameTheme = _resolveGameTheme(isDark);
    final resolvedThemeTag = _resolveThemeTag(gameTheme);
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
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 19,
            color: isDark ? Colors.white : const Color(0xFF1E2829),
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22.0, vertical: 18.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 1. Culturally authentic pastel badge
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            decoration: BoxDecoration(
                              color: gameTheme.badgeBg,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: gameTheme.borderColor,
                                width: 1.2,
                              ),
                            ),
                            child: Text(
                              resolvedThemeTag,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: gameTheme.badgeText,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // 2. Large Game-Specific NER Illustration Hero Card
                        Center(
                          child: Container(
                            width: 120,
                            height: 120,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: gameTheme.cardBg,
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                color: gameTheme.borderColor,
                                width: 1.5,
                              ),
                              boxShadow: isDark
                                  ? null
                                  : [
                                      BoxShadow(
                                        color: gameTheme.primaryColor.withValues(alpha: 0.08),
                                        blurRadius: 16,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                            ),
                            child: Center(
                              child: GameHubIllustration(
                                visual: gameTheme.visual,
                                size: 94,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // 3. Title & Description
                        Text(
                          title,
                          style: theme.textTheme.displayLarge?.copyWith(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : const Color(0xFF1B3B36),
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          description,
                          style: TextStyle(
                            fontSize: 15,
                            color: isDark ? Colors.white70 : const Color(0xFF4A5568),
                            height: 1.4,
                          ),
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 22),

                        // 4. Clean "HOW TO PLAY" Steps Card
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isDark ? Colors.white12 : gameTheme.borderColor.withValues(alpha: 0.8),
                              width: 1.5,
                            ),
                            boxShadow: isDark
                                ? null
                                : [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.03),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    gameTheme.howToPlayIcon,
                                    size: 17,
                                    color: gameTheme.primaryColor,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    context.tr('how_to_play'),
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.2,
                                      color: gameTheme.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              ...steps.asMap().entries.map((entry) {
                                final index = entry.key + 1;
                                final text = entry.value;
                                final isLast = index == steps.length;
                                return Padding(
                                  padding: EdgeInsets.only(bottom: isLast ? 0 : 14.0),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 28,
                                        height: 28,
                                        decoration: BoxDecoration(
                                          color: gameTheme.badgeBg,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: gameTheme.borderColor.withValues(alpha: 0.8),
                                            width: 1,
                                          ),
                                        ),
                                        child: Center(
                                          child: Text(
                                            '$index',
                                            style: TextStyle(
                                              color: gameTheme.badgeText,
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.only(top: 3.0),
                                          child: Text(
                                            text,
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w500,
                                              color: isDark ? Colors.white.withValues(alpha: 0.88) : const Color(0xFF2D3748),
                                              height: 1.38,
                                            ),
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

                        // Spacer pushes button comfortably to bottom on tall screens
                        const Spacer(),
                        const SizedBox(height: 20),

                        // 5. Large Tactile "Start Game" Button
                        SizedBox(
                          height: 58,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(builder: (context) => gameWidget),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: gameTheme.primaryColor,
                              foregroundColor: Colors.white,
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.play_arrow_rounded, size: 30),
                                SizedBox(width: 8),
                                Text(
                                  context.tr('start_game'),
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
