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
import '../common/game_results_screen.dart';
import '../../../../providers/app_provider.dart';

class FocusFinderScreen extends StatefulWidget {
  final int difficulty;
  const FocusFinderScreen({super.key, this.difficulty = 1});

  @override
  State<FocusFinderScreen> createState() => _FocusFinderScreenState();
}

class _FocusFinderScreenState extends State<FocusFinderScreen> {
  int _currentDifficulty = 1;
  late int _gridSize;
  
  late IconData _majorityIcon;
  late IconData _targetIcon;
  late int _targetIndex;
  
  int _mistakes = 0;
  int? _wrongTileIndex;
  bool _showWrongBanner = false;
  final Stopwatch _stopwatch = Stopwatch();

  final List<IconData> _iconPool = [
    Icons.apple, Icons.pets, Icons.directions_car, Icons.local_florist,
    Icons.favorite, Icons.star, Icons.wb_sunny, Icons.music_note,
    Icons.flight, Icons.beach_access, Icons.anchor, Icons.ac_unit,
    Icons.cake, Icons.face, Icons.eco, Icons.home
  ];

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
    
    // Select two random distinct icons
    _iconPool.shuffle();
    _majorityIcon = _iconPool[0];
    _targetIcon = _iconPool[1];
    
    _targetIndex = random.nextInt(_gridSize * _gridSize);
    _mistakes = 0;
    _wrongTileIndex = null;
    _showWrongBanner = false;
    
    _stopwatch.reset();
    _stopwatch.start();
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
      hintsUsed: 0,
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
        title: const Text('Focus Finder'),
        actions: [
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
                  'Level $_currentDifficulty',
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
                  const Text(
                    "Tap the odd one out!",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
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
                              ? "Oops! That's a matching icon. Find the different one!"
                              : "Spot the single unique symbol among the group",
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

                      return GestureDetector(
                        onTap: () => _onTileTap(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          decoration: BoxDecoration(
                            color: isWrong
                                ? (isDark ? Colors.red.shade900.withValues(alpha: 0.4) : Colors.red.shade100)
                                : (isDark ? const Color(0xFF1E2829) : const Color(0xFFE0F2F1)),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isWrong
                                  ? Colors.red
                                  : (isDark ? Colors.white12 : const Color(0xFF00796B).withValues(alpha: 0.3)),
                              width: isWrong ? 2.5 : 1.5,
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
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Icon(
                                isTarget ? _targetIcon : _majorityIcon,
                                size: _gridSize >= 5 ? 26 : 34,
                                color: isWrong ? Colors.red : const Color(0xFF00695C),
                              ),
                              if (isWrong)
                                Positioned(
                                  top: 4,
                                  right: 4,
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
