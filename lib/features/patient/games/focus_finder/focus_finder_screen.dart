import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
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
    
    _stopwatch.reset();
    _stopwatch.start();
  }

  void _onTileTap(int index) {
    if (index == _targetIndex) {
      _stopwatch.stop();
      _handleGameComplete();
    } else {
      setState(() {
        _mistakes++;
      });
      // Optionally provide brief visual feedback for mistake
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
    syncService.syncLocalDataToCloud(); 

    if (mounted) {
      context.read<AppProvider>().loadProgress();
      
      final double accuracyScore = accuracyInt / 100.0;
      
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => GameResultsScreen(
            totalChallenges: 1, 
            completedChallenges: 1,
            accuracy: accuracyScore,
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
    return Scaffold(
      appBar: AppBar(title: const Text('Focus Finder')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16.0),
              child: Text(
                "Tap the odd one out!",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: GridView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: _gridSize,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: _gridSize * _gridSize,
                    itemBuilder: (context, index) {
                      bool isTarget = index == _targetIndex;
                      return GestureDetector(
                        onTap: () => _onTileTap(index),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.red[100],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red[300]!, width: 2),
                          ),
                          child: Center(
                            child: Icon(
                              isTarget ? _targetIcon : _majorityIcon,
                              size: 32,
                              color: Colors.red[800],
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
