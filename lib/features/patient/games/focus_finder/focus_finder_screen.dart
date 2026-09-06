import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/models/game_session.dart';
import '../../../../data/local/hive_service.dart' as app_hive;
import '../../../../core/services/adaptive_intelligence_service.dart';
import '../../../../core/services/sync_service.dart';
import '../../../../core/services/voice_service.dart';
import '../common/game_results_screen.dart';
import '../common/ner_illustrations.dart';
import '../../../../providers/app_provider.dart';
import '../../../../core/localization/app_translations.dart';

class FocusFinderScreen extends StatefulWidget {
  final int difficulty;
  const FocusFinderScreen({super.key, this.difficulty = 1});

  @override
  State<FocusFinderScreen> createState() => _FocusFinderScreenState();
}

class _FocusFinderScreenState extends State<FocusFinderScreen> {
  int _currentDifficulty = 1;
  late int _gridSize;
  
  late NerItem _majorityItem;
  late NerItem _targetItem;
  late int _targetIndex;
  
  int _mistakes = 0;
  int? _wrongTileIndex;
  bool _showWrongBanner = false;
  int _hintsUsed = 0;
  bool _isHintActive = false;
  Set<int> _dimmedIndices = {};
  final Stopwatch _stopwatch = Stopwatch();

  final List<NerItem> _nerPool = List.from(NerItem.values);

  @override
  void initState() {
    super.initState();
    _currentDifficulty = widget.difficulty;
    _initializeGame();
  }

  void _initializeGame() {
    // Difficulty scaling for grid size
    if (_currentDifficulty <= 3) {
      _gridSize = 3; // 9 items
    } else if (_currentDifficulty <= 6) {
      _gridSize = 4; // 16 items
    } else if (_currentDifficulty <= 8) {
      _gridSize = 5; // 25 items
    } else {
      _gridSize = 6; // 36 items
    }

    final random = Random();
    
    // Select two random distinct NER items
    _nerPool.shuffle();
    _majorityItem = _nerPool[0];
    _targetItem = _nerPool[1];
    
    _targetIndex = random.nextInt(_gridSize * _gridSize);
    _mistakes = 0;
    _hintsUsed = 0;
    _isHintActive = false;
    _dimmedIndices.clear();
    _wrongTileIndex = null;
    _showWrongBanner = false;
    
    _stopwatch.reset();
    _stopwatch.start();

    // Voice prompt
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        final appProvider = context.read<AppProvider>();
        final lang = appProvider.voiceLanguage ?? appProvider.userLanguage ?? 'hi';
        final cleanLang = AppTranslations.normalizeLangCode(lang);
        final fallback = cleanLang == 'en'
            ? "Find the odd one out."
            : AppTranslations.get(cleanLang, 'find_odd_one');
        context.read<VoiceService>().speakKey(
          'focus_find',
          lang: lang,
          fallbackText: fallback.isNotEmpty ? fallback : "Find the odd one out.",
        );
      } catch (e) {
        debugPrint("FocusFinder voice prompt error: $e");
      }
    });
  }

  void _onTileTap(int index) {
    if (index == _targetIndex) {
      _stopwatch.stop();
      _handleGameComplete();
    } else {
      HapticFeedback.lightImpact();
      setState(() {
        _mistakes++;
        _wrongTileIndex = index;
        _showWrongBanner = true;
      });

      // Clear wrong visual feedback after 500ms
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted && _wrongTileIndex == index) {
          setState(() {
            _wrongTileIndex = null;
            _showWrongBanner = false;
          });
        }
      });
    }
  }

  void _useHint() {
    if (_isHintActive) return;

    final totalTiles = _gridSize * _gridSize;
    final wrongIndices = [for (int i = 0; i < totalTiles; i++) if (i != _targetIndex) i];
    wrongIndices.shuffle();
    final halfCount = (wrongIndices.length * 0.6).round();
    final toDim = wrongIndices.take(halfCount).toSet();

    setState(() {
      _hintsUsed++;
      _isHintActive = true;
      _dimmedIndices = toDim;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.lightbulb_rounded, color: Colors.amber, size: 20),
            const SizedBox(width: 8),
            Text(context.tr('hint_distractions_cleared'), style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: const Color(0xFF00796B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _handleGameComplete() async {
    final int completionTime = _stopwatch.elapsed.inSeconds;
    
    double accuracy = 100 - (_mistakes * 20.0);
    int accuracyInt = accuracy.clamp(0, 100).toInt();
    
    final double avgReactionTime = completionTime * 1000.0;
    final double cogScore = (accuracy * _currentDifficulty) - (completionTime * 0.5) - (_mistakes * 5);
    final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? 'guest_user';

    final session = GameSession(
      id: const Uuid().v4(),
      gameId: 'focus_finder',
      patientId: currentUserId,
      timestamp: DateTime.now(),
      difficultyLevel: _currentDifficulty,
      score: accuracyInt,
      accuracyPercentage: accuracyInt,
      completionTimeSeconds: completionTime,
      mistakes: _mistakes,
      hintsUsed: _hintsUsed,
      gameCategory: 'Attention & Focus',
      reactionTimeAverageMs: avgReactionTime,
      cognitiveScore: cogScore > 0 ? cogScore : 0,
    );

    final hiveService = context.read<app_hive.HiveService>();
    final adaptiveService = context.read<AdaptiveIntelligenceService>();
    final syncService = context.read<SyncService>();

    await hiveService.saveGameSession(session);
    int nextDifficulty = adaptiveService.processSessionAndGetNextDifficulty(session);
    await hiveService.saveQTable(adaptiveService.qLearningService.qTable);
    await hiveService.saveGameDifficulty('focus_finder', nextDifficulty);
    syncService.syncLocalDataToCloud().then((success) {
      if (mounted) {
        context.read<AppProvider>().setSyncStatus(success);
      }
    });

    if (mounted) {
      context.read<AppProvider>().loadProgress();
      
      final double accuracyScore = accuracyInt / 100.0;
      
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => GameResultsScreen(
            totalChallenges: 1, 
            completedChallenges: 1,
            accuracy: accuracyScore,
            currentLevel: _currentDifficulty,
            nextLevel: nextDifficulty,
            nextLevelWidget: FocusFinderScreen(difficulty: nextDifficulty),
          ),
        ),
      );
    }
  }
  
  @override
  void dispose() {
    _stopwatch.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('focus_finder')),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: TextButton.icon(
              onPressed: _useHint,
              icon: const Icon(Icons.lightbulb_rounded, size: 18, color: Colors.amber),
              label: Text(context.tr('hint'), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amber)),
              style: TextButton.styleFrom(
                backgroundColor: Colors.amber.withValues(alpha: 0.15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            margin: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF00796B).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF00796B).withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.stars, size: 16, color: Color(0xFF00796B)),
                const SizedBox(width: 4),
                Text(
                  context.tr('level_fmt', params: {'level': '$_currentDifficulty'}),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF00796B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Column(
                children: [
                  Text(
                    context.tr('find_odd_one'),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: _showWrongBanner
                          ? Colors.red.withValues(alpha: 0.15)
                          : const Color(0xFF00796B).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _showWrongBanner
                            ? Colors.red.withValues(alpha: 0.4)
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _showWrongBanner ? Icons.cancel_rounded : Icons.search_rounded,
                          size: 16,
                          color: _showWrongBanner ? Colors.red : const Color(0xFF00796B),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _showWrongBanner
                              ? context.tr('focus_wrong_tip')
                              : context.tr('focus_spot_unique'),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _showWrongBanner ? Colors.red : (isDark ? Colors.white70 : Colors.black87),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: _gridSize,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: _gridSize * _gridSize,
                    itemBuilder: (context, index) {
                      final bool isTarget = index == _targetIndex;
                      final bool isWrong = index == _wrongTileIndex;
                      final bool isDimmed = _dimmedIndices.contains(index);

                      final double illustrationSize = _gridSize == 3
                          ? 62.0
                          : (_gridSize == 4 ? 48.0 : (_gridSize == 5 ? 38.0 : 30.0));

                      return GestureDetector(
                        onTap: isDimmed ? null : () => _onTileTap(index),
                        child: Opacity(
                          opacity: isDimmed ? 0.18 : 1.0,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            decoration: BoxDecoration(
                              color: isWrong
                                  ? (isDark ? Colors.red.shade900.withValues(alpha: 0.4) : Colors.red.shade100)
                                  : (isDark ? const Color(0xFF182726) : const Color(0xFFF2F9F7)),
                              borderRadius: BorderRadius.circular(_gridSize >= 5 ? 12 : 16),
                              border: Border.all(
                                color: isWrong
                                    ? Colors.red
                                    : (isDark ? Colors.white12 : const Color(0xFF00796B).withValues(alpha: 0.3)),
                                width: isWrong ? 2.5 : 2.0,
                              ),
                              boxShadow: isWrong
                                  ? [
                                      BoxShadow(
                                        color: Colors.red.withValues(alpha: 0.3),
                                        blurRadius: 8,
                                        spreadRadius: 1,
                                      ),
                                    ]
                                  : [
                                      BoxShadow(
                                        color: const Color(0xFF00796B).withValues(alpha: 0.05),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(4.0),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  NerIllustration(
                                    item: isTarget ? _targetItem : _majorityItem,
                                    size: illustrationSize,
                                    color: isWrong ? Colors.red : null,
                                  ),
                                  if (isWrong)
                                    Positioned(
                                      top: 2,
                                      right: 2,
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.close, size: 10, color: Colors.white),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
