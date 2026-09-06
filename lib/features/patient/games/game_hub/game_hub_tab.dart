import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/app_provider.dart';
import '../../../../data/local/hive_service.dart' as app_hive;
import '../common/game_intro_screen.dart';
import '../common/ner_illustrations.dart';
import '../common/daily_thought_card.dart';
import '../memory_match/memory_match_screen.dart';
import '../pattern_path/pattern_path_screen.dart';
import '../focus_finder/focus_finder_screen.dart';
import '../memory_recall/memory_recall_screen.dart';
import '../../../../core/localization/app_translations.dart';

class GameHubTab extends StatelessWidget {
  const GameHubTab({super.key});

  String _getGameDescription(BuildContext context, String gameId) {
    final lang = AppTranslations.normalizeLangCode(context.watch<AppProvider>().userLanguage);
    switch (gameId) {
      case 'memory_match':
        switch (lang) {
          case 'hi': return 'टाइल के पीछे छिपे चाय बागान व प्रकृति प्रतीकों के जोड़े मिलाएं।';
          case 'bn': return 'টাইলসের পেছনে লুকানো চা বাগান ও প্রকৃতির প্রতীকের জোড়া মেলান।';
          case 'as': return 'টাইলৰ আঁৰত থকা চাহ বাগিচা আৰু প্ৰকৃতিৰ চিহ্নবোৰৰ যোৰ মেলাওক।';
          case 'mni': return 'তাইলগী মখাদা লুৎলিবা মহৌশাগী খুদমশিংগী চান্নবা জোরা থিবিয়ু।';
          case 'miz': return 'Thingpui huan leh thil siamte lem inrem zawng chhuak rawh.';
          default: return 'Match pairs of nature & tea garden symbols hidden behind tiles.';
        }
      case 'pattern_path':
        switch (lang) {
          case 'hi': return 'चमकते पत्थरों को याद रखें और जीवित रूट ब्रिज मार्ग बनाएं।';
          case 'bn': return 'উজ্জ্বল পাথর মনে রাখুন এবং জীবন্ত রুট ব্রিজের পথ অনুসরণ করুন।';
          case 'as': return 'জ্বলি থকা শিলবোৰ মনত ৰাখি জীৱন্ত ৰুট ব্ৰিজৰ পথ অনুসৰণ কৰক।';
          case 'mni': return 'ঙাল্লিবা নুংশিং নীংশিংদুনা লিভিং রুট থোংগী লম্বি য়াৎলু।';
          case 'miz': return 'Lung engte hre reng la, thing zung leilawn zawh rawh.';
          default: return 'Memorize illuminated stones and trace the root bridge trail.';
        }
      case 'focus_finder':
        switch (lang) {
          case 'hi': return 'काजीरंगा के घास के मैदान में एकमात्र अनोखे वन्यजीव प्रतीक को पहचानें।';
          case 'bn': return 'কাজিরাঙ্গার তৃণভূমিতে থাকা একক অনন্য বন্যপ্রাণী প্রতীক খুঁজুন।';
          case 'as': return 'কাজিৰঙাৰ ঘাঁহনিত থকা অনন্য বন্যপ্ৰাণীৰ চিহ্নটো বিচাৰি উলিয়াওক।';
          case 'mni': return 'কাজিরঙ্গা লম্লক্তা লৈবা তোঙানবা শা-উচেককী খুদম অমা থিদোকউ।';
          case 'miz': return 'Kaziranga ramhnuaia ramsa lem danglam bik zawng rawh.';
          default: return 'Spot the single unique wildlife symbol in the Kaziranga grassland.';
        }
      case 'memory_recall':
        switch (lang) {
          case 'hi': return 'पूर्वोत्तर की सांस्कृतिक धरोहर के शब्दों को याद करें और बताएं।';
          case 'bn': return 'উত্তর-পূর্বের সাংস্কৃতিক ঐতিহ্যের শব্দ মনে রাখুন এবং স্মরণ করুন।';
          case 'as': return 'উত্তৰ-পূবৰ সাংস্কৃতিক ঐতিহ্যৰ শব্দবোৰ মনত ৰাখি কওক।';
          case 'mni': return 'নোংপোক-অৱাংগী হেরিতেজ ৱাহৈশিং নীংশিংদুনা থোকহল্লু।';
          case 'miz': return 'Chhim-chhak zia-rang thumal te hre reng la, sawi chhuak rawh.';
          default: return 'Memorize North-East cultural words and recall them accurately.';
        }
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final hiveService = context.read<app_hive.HiveService>();
    final mmLevel = hiveService.getGameDifficulty('memory_match');
    final ppLevel = hiveService.getGameDifficulty('pattern_path');
    final ffLevel = hiveService.getGameDifficulty('focus_finder');
    final mrLevel = hiveService.getGameDifficulty('memory_recall');

    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final screenW = MediaQuery.of(context).size.width;
    final userLang = context.watch<AppProvider>().userLanguage;
    final isRegional = AppTranslations.normalizeLangCode(userLang) != 'en';

    // Responsive aspect ratio: compact card height with zero empty space below description
    double gridRatio = 0.88;
    if (isRegional || textScale > 1.05) {
      gridRatio = 0.84;
    }
    if (screenW < 360) {
      gridRatio -= 0.04;
    }

    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header with title and subtitle (clean and spacious)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.eco_rounded, size: 24, color: Color(0xFF2E7D32)),
                    const SizedBox(width: 8),
                    Text(
                      context.tr('cognitive_games'),
                      style: theme.textTheme.displayLarge?.copyWith(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF1B3B36),
                        letterSpacing: -0.3,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  context.tr('cognitive_games_sub'),
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.white70 : const Color(0xFF5A6E68),
                    height: 1.3,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // 2x2 Grid of Culturally-Themed Game Cards
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: gridRatio,
              children: [
                _buildGameCard(
                  context: context,
                  title: context.tr('memory_match'),
                  category: context.tr('memory_match_sub'),
                  visual: GameHubVisual.memoryMatch,
                  level: mmLevel,
                  description: _getGameDescription(context, 'memory_match'),
                  challengeCount: 2 + (mmLevel - 1),
                  themeTag: '🌿 Assam Tea Estates Edition',
                  cardBg: const Color(0xFFFFF5F7),
                  borderColor: const Color(0xFFFED7E2),
                  accentColor: const Color(0xFFD81B60),
                  screenBuilder: () => MemoryMatchScreen(difficulty: mmLevel),
                ),
                _buildGameCard(
                  context: context,
                  title: context.tr('pattern_path'),
                  category: context.tr('pattern_path_sub'),
                  visual: GameHubVisual.patternPath,
                  level: ppLevel,
                  description: _getGameDescription(context, 'pattern_path'),
                  challengeCount: 2 + ppLevel,
                  themeTag: '🌱 Living Root Bridge Trail (Meghalaya)',
                  cardBg: const Color(0xFFF0FDF4),
                  borderColor: const Color(0xFFBBF7D0),
                  accentColor: const Color(0xFF16A34A),
                  screenBuilder: () => PatternPathScreen(difficulty: ppLevel),
                ),
                _buildGameCard(
                  context: context,
                  title: context.tr('focus_finder'),
                  category: context.tr('focus_finder_sub'),
                  visual: GameHubVisual.focusFinder,
                  level: ffLevel,
                  description: _getGameDescription(context, 'focus_finder'),
                  challengeCount: 1,
                  themeTag: '🦏 Kaziranga Safari Focus',
                  cardBg: const Color(0xFFFFFBEB),
                  borderColor: const Color(0xFFFDE68A),
                  accentColor: const Color(0xFFD97706),
                  screenBuilder: () => FocusFinderScreen(difficulty: ffLevel),
                ),
                _buildGameCard(
                  context: context,
                  title: context.tr('memory_recall'),
                  category: context.tr('memory_recall_sub'),
                  visual: GameHubVisual.memoryRecall,
                  level: mrLevel,
                  description: _getGameDescription(context, 'memory_recall'),
                  challengeCount: 2 + (mrLevel ~/ 2),
                  themeTag: '🏔️ North-East Heritage Echoes',
                  cardBg: const Color(0xFFF0F4F8),
                  borderColor: const Color(0xFFD1E2EE),
                  accentColor: const Color(0xFF2563EB),
                  screenBuilder: () => MemoryRecallScreen(difficulty: mrLevel),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Positive Calming Thought Card (Guaranteed distinct from Home page)
            DailyThoughtCard(
              page: DailyThoughtPage.games,
              isDark: isDark,
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildGameCard({
    required BuildContext context,
    required String title,
    required String category,
    required GameHubVisual visual,
    required int level,
    required String description,
    required int challengeCount,
    required String themeTag,
    required Color cardBg,
    required Color borderColor,
    required Color accentColor,
    required Widget Function() screenBuilder,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => GameIntroScreen(
                  title: title,
                  description: description,
                  challengeCount: challengeCount,
                  icon: Icons.psychology_rounded,
                  themeTag: themeTag,
                  visual: visual,
                  gameWidget: screenBuilder(),
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Sleek compact illustration container
                Container(
                  width: 44,
                  height: 44,
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF263238) : Colors.white,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: borderColor.withValues(alpha: 0.8),
                    ),
                  ),
                  child: Center(
                    child: GameHubIllustration(
                      visual: visual,
                      size: 38,
                    ),
                  ),
                ),
                const SizedBox(height: 5),

                // Category tag (First point only)
                Text(
                  category.contains('•') ? category.split('•').first.trim() : category,
                  style: TextStyle(
                    fontSize: 10.0,
                    fontWeight: FontWeight.w600,
                    color: accentColor,
                    letterSpacing: 0.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),

                // Title
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1B3B36),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),

                // Level pill & arrow
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: accentColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        context.tr('level_fmt', params: {'level': '$level'}),
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          color: accentColor,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.arrow_forward_rounded,
                      size: 13,
                      color: accentColor,
                    ),
                  ],
                ),
                const SizedBox(height: 4),

                // Clean 3-line description showing complete text without ellipsis
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 11.2,
                    color: isDark ? Colors.white70 : const Color(0xFF5A6E68),
                    height: 1.22,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

