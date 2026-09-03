import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Services & Models
import '../../../../core/models/game_session.dart';
import '../../../../data/local/hive_service.dart' as app_hive;
import '../../../../core/services/adaptive_intelligence_service.dart';
import '../../../../core/services/sync_service.dart';
import '../../../../core/services/voice_service.dart';
import '../common/game_results_screen.dart';
import '../../../../providers/app_provider.dart';

class MemoryMatchScreen extends StatefulWidget {
  final int difficulty;
  const MemoryMatchScreen({super.key, this.difficulty = 1});

  @override
  State<MemoryMatchScreen> createState() => _MemoryMatchScreenState();
}

class _MemoryMatchScreenState extends State<MemoryMatchScreen> {
  // Game State
  int _currentDifficulty = 1; 
  late int _totalPairs;
  
  List<IconData> _cards = [];
  List<bool> _cardFlips = [];
  List<bool> _cardMatches = [];
  
  int _previousIndex = -1;
  bool _flipProcessing = false;
  
  // Metrics
  int _moves = 0;
  int _mistakes = 0;
  int _hintsUsed = 0;
  List<int> _hintCardIndices = [];
  bool _isHintActive = false;
  final Stopwatch _stopwatch = Stopwatch();

  @override
  void initState() {
    super.initState();
    _currentDifficulty = widget.difficulty; 
    _initializeGame();
  }

  void _initializeGame() {
    _totalPairs = 2 + (_currentDifficulty - 1);
    
    // North-East Nature & Heritage Icons:
    // Tea leaves, Forest, Morning Sun, River, Wildlife, Wild Orchid, Hills, Lotus, Tea Cup, Twilight, Ferry, Woods
    List<IconData> icons = [
      Icons.eco_rounded,
      Icons.park_rounded,
      Icons.wb_sunny_rounded,
      Icons.water_drop_rounded,
      Icons.pets_rounded,
      Icons.local_florist_rounded,
      Icons.terrain_rounded,
      Icons.spa_rounded,
      Icons.local_cafe_rounded,
      Icons.wb_twilight_rounded,
      Icons.anchor_rounded,
      Icons.nature_people_rounded,
    ];
    
    // Pick enough icons for pairs
    List<IconData> selectedIcons = icons.take(_totalPairs).toList();
    
    // Duplicate for pairs and shuffle
    _cards = [...selectedIcons, ...selectedIcons];
    _cards.shuffle();
    
    _cardFlips = List.filled(_cards.length, false);
    _cardMatches = List.filled(_cards.length, false);
    
    _moves = 0;
    _mistakes = 0;
    _hintsUsed = 0;
    _hintCardIndices = [];
    _isHintActive = false;
    _previousIndex = -1;
    _flipProcessing = false;
    
    _stopwatch.reset();
    _stopwatch.start();
    
    // Voice prompt
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<VoiceService>().speak("Find all the matching pairs!");
    });
  }

  void _onCardTap(int index) {
    if (_flipProcessing || _cardFlips[index] || _cardMatches[index]) return;

    setState(() {
      _cardFlips[index] = true;
    });

    if (_previousIndex == -1) {
      _previousIndex = index;
    } else {
      _moves++;
      _flipProcessing = true;
      
      if (_cards[_previousIndex] == _cards[index]) {
        // Match found
        _cardMatches[_previousIndex] = true;
        _cardMatches[index] = true;
        _previousIndex = -1;
        _flipProcessing = false;
        
        _checkWinCondition();
      } else {
        // No match
        _mistakes++;
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            setState(() {
              _cardFlips[_previousIndex] = false;
              _cardFlips[index] = false;
              _previousIndex = -1;
              _flipProcessing = false;
            });
          }
        });
      }
    }
  }

  void _useHint() {
    if (_flipProcessing || _isHintActive) return;

    // Find first unmatched pair
    int firstIdx = -1;
    int secondIdx = -1;

    for (int i = 0; i < _cards.length; i++) {
      if (!_cardMatches[i]) {
        for (int j = i + 1; j < _cards.length; j++) {
          if (!_cardMatches[j] && _cards[i] == _cards[j]) {
            firstIdx = i;
            secondIdx = j;
            break;
          }
        }
        if (firstIdx != -1) break;
      }
    }

    if (firstIdx == -1 || secondIdx == -1) return;

    setState(() {
      _hintsUsed++;
      _isHintActive = true;
      _hintCardIndices = [firstIdx, secondIdx];
      _cardFlips[firstIdx] = true;
      _cardFlips[secondIdx] = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.lightbulb_rounded, color: Colors.amber, size: 20),
            SizedBox(width: 8),
            Text("Hint: Here is a matching pair! ✨", style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        duration: const Duration(milliseconds: 1600),
        backgroundColor: const Color(0xFF00796B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );

    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted && _isHintActive) {
        setState(() {
          if (!_cardMatches[firstIdx] && _previousIndex != firstIdx) {
            _cardFlips[firstIdx] = false;
          }
          if (!_cardMatches[secondIdx] && _previousIndex != secondIdx) {
            _cardFlips[secondIdx] = false;
          }
          _hintCardIndices.clear();
          _isHintActive = false;
        });
      }
    });
  }

  void _checkWinCondition() {
    if (!_cardMatches.contains(false)) {
      _stopwatch.stop();
      _handleGameComplete();
    }
  }

  Future<void> _handleGameComplete() async {
    final int completionTime = _stopwatch.elapsed.inSeconds;
    
    // Accuracy calculation: Minimum moves is _totalPairs. 
    // If moves == _totalPairs, accuracy is 100%.
    double accuracy = (_totalPairs / (_moves == 0 ? 1 : _moves)) * 100;
    int accuracyInt = accuracy.clamp(0, 100).toInt();
    
    // 1. Create Session
    final double avgReactionTime = _moves > 0 ? (completionTime * 1000) / _moves : 0;
    // Basic cognitive score calculation (higher is better):
    // Accuracy * difficulty factor - penalty for time and mistakes
    final double cogScore = (accuracy * _currentDifficulty) - (completionTime * 0.1) - (_mistakes * 5);
    
    final String currentUserId = FirebaseAuth.instance.currentUser?.uid ?? 'guest_user';
    
    final session = GameSession(
      id: const Uuid().v4(),
      gameId: 'memory_match',
      patientId: currentUserId,
      timestamp: DateTime.now(),
      difficultyLevel: _currentDifficulty,
      score: accuracyInt, // using accuracy as score for now
      accuracyPercentage: accuracyInt,
      completionTimeSeconds: completionTime,
      mistakes: _mistakes,
      hintsUsed: _hintsUsed,
      gameCategory: 'Memory & Recognition',
      reactionTimeAverageMs: avgReactionTime,
      cognitiveScore: cogScore > 0 ? cogScore : 0,
    );

    // Get Services
    final hiveService = context.read<app_hive.HiveService>();
    final adaptiveService = context.read<AdaptiveIntelligenceService>();
    final syncService = context.read<SyncService>();
    final voiceService = context.read<VoiceService>();

    // 2. Hive -> Save Immediately
    await hiveService.saveGameSession(session);
    
    // 3 & 4. QLearning -> Update Q-table & Calculate Next Difficulty
    int nextDifficulty = adaptiveService.processSessionAndGetNextDifficulty(session);
    
    // Save Q-Table and Latest Difficulty to Hive
    final qLearningService = adaptiveService.qLearningService;
    await hiveService.saveQTable(qLearningService.qTable);
    await hiveService.saveGameDifficulty('memory_match', nextDifficulty);
    
    // 5. Trigger Sync
    syncService.syncLocalDataToCloud().then((success) {
      if (mounted) {
        context.read<AppProvider>().setSyncStatus(success);
      }
    });

    // Trigger UI Update for Progress and Dashboard
    if (mounted) {
      context.read<AppProvider>().loadProgress();
    }

    // Voice Feedback
    voiceService.speak("Great Job! You matched all the pairs.");

    // UI Feedback
    if (mounted) {
      final double accuracyScore = accuracyInt / 100.0;
      
      // Push new Game Results Screen
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => GameResultsScreen(
            totalChallenges: _totalPairs, 
            completedChallenges: _totalPairs,
            accuracy: accuracyScore,
            currentLevel: _currentDifficulty,
            nextLevel: nextDifficulty,
            nextLevelWidget: MemoryMatchScreen(difficulty: nextDifficulty),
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
        title: const Text('Memory Match'),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: TextButton.icon(
              onPressed: _useHint,
              icon: const Icon(Icons.lightbulb_rounded, size: 18, color: Colors.amber),
              label: const Text('Hint', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber)),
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
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                "Find all the matching pairs!",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _totalPairs > 6 ? 4 : 3, // scale columns with difficulty
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: _cards.length,
                itemBuilder: (context, index) {
                  final bool isFlipped = _cardFlips[index] || _cardMatches[index];
                  final bool isHinted = _hintCardIndices.contains(index);
                  final isDark = Theme.of(context).brightness == Brightness.dark;

                  return GestureDetector(
                    onTap: () => _onCardTap(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      decoration: BoxDecoration(
                        color: isFlipped
                            ? (isHinted
                                ? Colors.amber.shade50
                                : (_cardMatches[index]
                                    ? const Color(0xFFE0F2F1)
                                    : (isDark ? const Color(0xFF1E2829) : Colors.white)))
                            : (isDark ? const Color(0xFF004D40) : const Color(0xFF00796B)),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isHinted
                              ? Colors.amber.shade700
                              : (_cardMatches[index]
                                  ? const Color(0xFF00796B)
                                  : (isFlipped
                                      ? const Color(0xFF00796B).withValues(alpha: 0.4)
                                      : const Color(0xFF004D40))),
                          width: isHinted ? 3 : 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: isHinted
                                ? Colors.amber.withValues(alpha: 0.3)
                                : const Color(0xFF00796B).withValues(alpha: 0.15),
                            blurRadius: isHinted ? 10 : 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Center(
                        child: isFlipped
                            ? Icon(
                                _cards[index],
                                size: 42,
                                color: isHinted ? Colors.amber.shade800 : const Color(0xFF00796B),
                              )
                            : const Icon(Icons.eco_rounded, size: 36, color: Colors.white70),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
