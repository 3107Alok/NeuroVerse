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
import '../../../../core/services/voice_service.dart';
import '../common/game_results_screen.dart';
import '../../../../providers/app_provider.dart';

class PatternPathScreen extends StatefulWidget {
  final int difficulty;
  const PatternPathScreen({super.key, this.difficulty = 1});

  @override
  State<PatternPathScreen> createState() => _PatternPathScreenState();
}

class _PatternPathScreenState extends State<PatternPathScreen> {
  int _currentDifficulty = 1;
  
  late int _gridSize; // 2 for 2x2, 3 for 3x3, etc.
  late int _sequenceLength;
  
  List<int> _sequence = [];
  int _userStep = 0;
  
  int _activeTile = -1;
  bool _isPlayingSequence = false;
  
  int _mistakes = 0;
  final Stopwatch _stopwatch = Stopwatch();

  @override
  void initState() {
    super.initState();
    _currentDifficulty = widget.difficulty;
    _initializeGame();
  }

  void _initializeGame() {
    // Difficulty scaling
    if (_currentDifficulty <= 3) {
      _gridSize = 2; // 2x2
    } else if (_currentDifficulty <= 7) {
      _gridSize = 3; // 3x3
    } else {
      _gridSize = 4; // 4x4
    }
    
    _sequenceLength = 2 + _currentDifficulty; // Level 1 = 3 steps, Level 5 = 7 steps
    
    _sequence.clear();
    final random = Random();
    int totalTiles = _gridSize * _gridSize;
    for (int i = 0; i < _sequenceLength; i++) {
      _sequence.add(random.nextInt(totalTiles));
    }

    _userStep = 0;
    _mistakes = 0;
    _activeTile = -1;
    
    _stopwatch.reset();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VoiceService>().speak("Watch the pattern closely.");
    });
    
    _playSequence();
  }

  Future<void> _playSequence() async {
    setState(() {
      _isPlayingSequence = true;
    });

    // Wait a moment before starting
    await Future.delayed(const Duration(seconds: 1));

    for (int i = 0; i < _sequence.length; i++) {
      if (!mounted) return;
      
      setState(() {
        _activeTile = _sequence[i];
      });
      
      await Future.delayed(const Duration(milliseconds: 600));
      
      if (!mounted) return;
      
      setState(() {
        _activeTile = -1; // turn off
      });
      
      await Future.delayed(const Duration(milliseconds: 300));
    }

    if (!mounted) return;
    setState(() {
      _isPlayingSequence = false;
    });
    
    _stopwatch.start();
  }

  void _onTileTap(int index) {
    if (_isPlayingSequence) return;

    if (index == _sequence[_userStep]) {
      // Correct tap
      setState(() {
        _activeTile = index;
      });
      
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          setState(() {
            _activeTile = -1;
          });
        }
      });

      _userStep++;

      if (_userStep == _sequenceLength) {
        _stopwatch.stop();
        _handleGameComplete();
      }
    } else {
      // Incorrect tap
      _mistakes++;
      setState(() {
        _isPlayingSequence = true; // Block input
      });
      
      // Show error feedback (blink red or simply restart sequence)
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          _userStep = 0;
          _playSequence(); // Replay the sequence on mistake
        }
      });
    }
  }

  Future<void> _handleGameComplete() async {
    final int completionTime = _stopwatch.elapsed.inSeconds;
    
    double accuracy = 100 - (_mistakes * 15.0);
    int accuracyInt = accuracy.clamp(0, 100).toInt();
    
    final double avgReactionTime = completionTime * 1000.0 / _sequenceLength;
    final double cogScore = (accuracy * _currentDifficulty) - (completionTime * 0.5) - (_mistakes * 5);
    final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? 'guest_user';

    final session = GameSession(
      id: const Uuid().v4(),
      gameId: 'pattern_path',
      patientId: currentUserId,
      timestamp: DateTime.now(),
      difficultyLevel: _currentDifficulty,
      score: accuracyInt,
      accuracyPercentage: accuracyInt,
      completionTimeSeconds: completionTime,
      mistakes: _mistakes,
      hintsUsed: 0,
      gameCategory: 'Memory & Recognition',
      reactionTimeAverageMs: avgReactionTime,
      cognitiveScore: cogScore > 0 ? cogScore : 0,
    );

    final hiveService = context.read<app_hive.HiveService>();
    final adaptiveService = context.read<AdaptiveIntelligenceService>();
    final syncService = context.read<SyncService>();
    final voiceService = context.read<VoiceService>();

    await hiveService.saveGameSession(session);
    int nextDifficulty = adaptiveService.processSessionAndGetNextDifficulty(session);
    await hiveService.saveQTable(adaptiveService.qLearningService.qTable);
    await hiveService.saveGameDifficulty('pattern_path', nextDifficulty);
    syncService.syncLocalDataToCloud().then((success) {
      if (mounted) {
        context.read<AppProvider>().setSyncStatus(success);
      }
    });

    voiceService.speak("Excellent! You remembered the pattern.");

    if (mounted) {
      context.read<AppProvider>().loadProgress();
      
      final double accuracyScore = accuracyInt / 100.0;
      
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => GameResultsScreen(
            totalChallenges: _sequenceLength, 
            completedChallenges: _sequenceLength,
            accuracy: accuracyScore,
            currentLevel: _currentDifficulty,
            nextLevel: nextDifficulty,
            nextLevelWidget: PatternPathScreen(difficulty: nextDifficulty),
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
      appBar: AppBar(
        title: const Text('Pattern Path'),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.stars, size: 16, color: Colors.orange),
                const SizedBox(width: 4),
                Text(
                  'Level $_currentDifficulty',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Text(
                _isPlayingSequence ? "Watch the pattern..." : "Repeat the pattern!",
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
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
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemCount: _gridSize * _gridSize,
                    itemBuilder: (context, index) {
                      bool isActive = index == _activeTile;
                      return GestureDetector(
                        onTap: () => _onTileTap(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          decoration: BoxDecoration(
                            color: isActive ? Colors.orangeAccent : Colors.orange[200],
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.orange, width: isActive ? 4 : 2),
                            boxShadow: [
                              if (isActive)
                                const BoxShadow(color: Colors.orange, blurRadius: 12, spreadRadius: 2)
                            ]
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
