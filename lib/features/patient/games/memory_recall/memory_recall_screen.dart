import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/models/game_session.dart';
import '../../../../data/local/hive_service.dart' as app_hive;
import '../../../../core/services/adaptive_intelligence_service.dart';
import '../../../../core/services/sync_service.dart';

class MemoryRecallScreen extends StatefulWidget {
  const MemoryRecallScreen({super.key});

  @override
  State<MemoryRecallScreen> createState() => _MemoryRecallScreenState();
}

class _MemoryRecallScreenState extends State<MemoryRecallScreen> {
  int _currentDifficulty = 1;
  late int _targetCount;
  
  List<String> _targetWords = [];
  List<String> _options = [];
  List<String> _selectedWords = [];
  
  bool _isMemorizePhase = true;
  int _mistakes = 0;
  final Stopwatch _stopwatch = Stopwatch();

  final List<String> _wordPool = [
    "Apple", "Dog", "House", "Car", "Tree", "Book", "Sun", "Water", 
    "Bird", "Phone", "Chair", "Shoe", "Clock", "Pen", "Moon", "Fish",
    "Star", "Bread", "Cup", "Hat"
  ];

  @override
  void initState() {
    super.initState();
    _currentDifficulty = 1;
    _initializeGame();
  }

  void _initializeGame() {
    // Difficulty scaling
    _targetCount = 2 + (_currentDifficulty ~/ 2); // L1=2, L3=3, L5=4...
    if (_targetCount > 8) _targetCount = 8;
    
    _wordPool.shuffle();
    _targetWords = _wordPool.take(_targetCount).toList();
    
    // Generate distractors
    List<String> distractors = _wordPool.skip(_targetCount).take(_targetCount + 2).toList();
    _options = [..._targetWords, ...distractors];
    _options.shuffle();
    
    _selectedWords.clear();
    _isMemorizePhase = true;
    _mistakes = 0;
    
    // Allow 5 seconds to memorize, then switch phase
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          _isMemorizePhase = false;
        });
        _stopwatch.reset();
        _stopwatch.start();
      }
    });
  }

  void _onWordTap(String word) {
    if (_isMemorizePhase) return;
    
    setState(() {
      if (_selectedWords.contains(word)) {
        _selectedWords.remove(word);
      } else {
        _selectedWords.add(word);
      }
    });
    
    // Check win condition if they selected the required amount
    if (_selectedWords.length == _targetCount) {
      _checkResults();
    }
  }

  void _checkResults() {
    _stopwatch.stop();
    _mistakes = 0;
    
    for (String word in _selectedWords) {
      if (!_targetWords.contains(word)) {
        _mistakes++;
      }
    }
    
    // If they missed any targets, they also implicitly made mistakes by omitting them,
    // but counting false positives is enough for this simple prototype.
    if (_mistakes == 0) {
      _handleGameComplete();
    } else {
      // Show error, clear selections, let them try again
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Not quite right. Try again!")),
      );
      setState(() {
        _selectedWords.clear();
        _stopwatch.start();
      });
    }
  }

  Future<void> _handleGameComplete() async {
    final int completionTime = _stopwatch.elapsed.inSeconds;
    
    double accuracy = 100 - (_mistakes * 25.0);
    int accuracyInt = accuracy.clamp(0, 100).toInt();
    
    final session = GameSession(
      id: const Uuid().v4(),
      gameId: 'memory_recall',
      patientId: 'mock_patient_id',
      timestamp: DateTime.now(),
      difficultyLevel: _currentDifficulty,
      score: accuracyInt,
      accuracyPercentage: accuracyInt,
      completionTimeSeconds: completionTime,
      mistakes: _mistakes,
      hintsUsed: 0,
    );

    final hiveService = context.read<app_hive.HiveService>();
    final adaptiveService = context.read<AdaptiveIntelligenceService>();
    final syncService = context.read<SyncService>();

    await hiveService.saveGameSession(session);
    int nextDifficulty = adaptiveService.processSessionAndGetNextDifficulty(session);
    await hiveService.saveQTable(adaptiveService.qLearningService.qTable);
    syncService.syncLocalDataToCloud(); 

    if (mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Text("Well Remembered!"),
          content: Text("You recalled all words in $completionTime seconds.\n\nMistakes: $_mistakes\nNext Difficulty Level: $nextDifficulty"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop(); 
              },
              child: const Text("Finish"),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  _currentDifficulty = nextDifficulty;
                  _initializeGame();
                });
              },
              child: const Text("Play Again"),
            )
          ],
        )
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
      appBar: AppBar(title: const Text('Memory Recall')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Text(
                _isMemorizePhase ? "Memorize these words:" : "Select the words you saw:",
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
            if (_isMemorizePhase)
              Expanded(
                child: Center(
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    alignment: WrapAlignment.center,
                    children: _targetWords.map((word) => Chip(
                      label: Text(word, style: const TextStyle(fontSize: 24)),
                      backgroundColor: Colors.teal[100],
                    )).toList(),
                  ),
                ),
              )
            else
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 3,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: _options.length,
                  itemBuilder: (context, index) {
                    final word = _options[index];
                    final isSelected = _selectedWords.contains(word);
                    return ElevatedButton(
                      onPressed: () => _onWordTap(word),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isSelected ? Colors.teal : Colors.grey[200],
                        foregroundColor: isSelected ? Colors.white : Colors.black87,
                      ),
                      child: Text(word, style: const TextStyle(fontSize: 20)),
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
