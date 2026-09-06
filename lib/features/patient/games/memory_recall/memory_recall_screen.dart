import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/models/game_session.dart';
import '../../../../data/local/hive_service.dart' as app_hive;
import '../../../../core/services/adaptive_intelligence_service.dart';
import '../../../../core/services/sync_service.dart';
import '../../../../core/services/voice_service.dart';
import '../../../../providers/app_provider.dart';
import '../common/game_results_screen.dart';
import '../../../../core/localization/app_translations.dart';

class MemoryRecallScreen extends StatefulWidget {
  final int difficulty;
  const MemoryRecallScreen({super.key, this.difficulty = 1});

  @override
  State<MemoryRecallScreen> createState() => _MemoryRecallScreenState();
}

class _MemoryRecallScreenState extends State<MemoryRecallScreen> {
  int _currentDifficulty = 1;
  late int _targetCount;
  
  List<String> _targetWords = [];
  List<String> _options = [];
  final List<String> _selectedWords = [];
  
  bool _isMemorizePhase = true;
  int _mistakes = 0;
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _memorizeTimer;
  int _memorizeTotalSeconds = 5;
  int _memorizeSecondsRemaining = 5;

  int _hintsUsed = 0;
  String? _hintWord;

  final List<String> _wordPool = [
    "Majuli", "Kaziranga", "Hornbill", "Brahmaputra", "Bamboo", "Orchid", 
    "Loktak", "Sikkim", "Cherrapunji", "Tawang", "Shillong", "Assam Tea", 
    "Rhino", "Muga Silk", "Kamakhya", "Namdapha", "Imphal", "Kohima", 
    "Aizawl", "Agartala", "Gangtok", "Monastery"
  ];

  @override
  void initState() {
    super.initState();
    _currentDifficulty = widget.difficulty;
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
    _hintsUsed = 0;
    _hintWord = null;
    
    // Set timer based on difficulty (5-7 seconds)
    _memorizeTotalSeconds = _targetCount >= 4 ? 6 : 5;
    _memorizeSecondsRemaining = _memorizeTotalSeconds;

    _memorizeTimer?.cancel();
    _memorizeTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_memorizeSecondsRemaining > 1) {
        setState(() {
          _memorizeSecondsRemaining--;
        });
      } else {
        timer.cancel();
        setState(() {
          _memorizeSecondsRemaining = 0;
          _isMemorizePhase = false;
        });
        _stopwatch.reset();
        _stopwatch.start();
      }
    });

    // Voice prompt
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      try {
        final appProvider = context.read<AppProvider>();
        final lang = appProvider.voiceLanguage ?? appProvider.userLanguage ?? 'hi';
        final cleanLang = AppTranslations.normalizeLangCode(lang);
        final fallback = cleanLang == 'en'
            ? "Memorize these words."
            : AppTranslations.get(cleanLang, 'memorize_words').replaceAll(':', '').trim();
        context.read<VoiceService>().speakKey(
          'recall_words',
          lang: lang,
          fallbackText: fallback.isNotEmpty ? fallback : "Memorize these words.",
        );
      } catch (e) {
        debugPrint("MemoryRecall voice prompt error: $e");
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

  void _useHint() {
    if (_isMemorizePhase) return;
    
    // Find an unselected target word
    final unselected = _targetWords.where((w) => !_selectedWords.contains(w)).toList();
    if (unselected.isEmpty) return;

    final hintWord = unselected.first;
    setState(() {
      _hintsUsed++;
      _hintWord = hintWord;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.lightbulb_rounded, color: Colors.amber, size: 20),
            const SizedBox(width: 8),
            Text("Hint: Think of '$hintWord'!", style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: const Color(0xFF00796B),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _hintWord == hintWord) {
        setState(() {
          _hintWord = null;
        });
      }
    });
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
      hintsUsed: _hintsUsed,
    );

    final hiveService = context.read<app_hive.HiveService>();
    final adaptiveService = context.read<AdaptiveIntelligenceService>();
    final syncService = context.read<SyncService>();

    await hiveService.saveGameSession(session);
    int nextDifficulty = adaptiveService.processSessionAndGetNextDifficulty(session);
    await hiveService.saveQTable(adaptiveService.qLearningService.qTable);
    await hiveService.saveGameDifficulty('memory_recall', nextDifficulty);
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
            totalChallenges: _targetCount, 
            completedChallenges: _targetCount,
            accuracy: accuracyScore,
            currentLevel: _currentDifficulty,
            nextLevel: nextDifficulty,
            nextLevelWidget: MemoryRecallScreen(difficulty: nextDifficulty),
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _memorizeTimer?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('memory_recall')),
        actions: [
          if (!_isMemorizePhase)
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
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                _isMemorizePhase ? context.tr('memorize_words') : context.tr('select_words'),
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
            if (_isMemorizePhase) ...[
              // Countdown Timer Badge & Progress Bar
              Center(
                child: Container(
                  margin: const EdgeInsets.only(top: 4, bottom: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00796B).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF00796B).withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.timer_outlined, color: Color(0xFF00796B), size: 20),
                      const SizedBox(width: 8),
                      Text(
                        context.tr('memorize_timer_fmt', params: {'sec': '$_memorizeSecondsRemaining'}),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF00796B),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: _memorizeSecondsRemaining / _memorizeTotalSeconds,
                  backgroundColor: isDark ? Colors.white12 : Colors.grey.shade200,
                  valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF00796B)),
                  minHeight: 6,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: Center(
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    alignment: WrapAlignment.center,
                    children: _targetWords.map((word) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E2829) : const Color(0xFFE0F2F1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFF00796B).withValues(alpha: 0.4), width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF00796B).withValues(alpha: 0.08),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        word,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF004D40),
                        ),
                      ),
                    )).toList(),
                  ),
                ),
              ),
            ] else
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 2.6,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  itemCount: _options.length,
                  itemBuilder: (context, index) {
                    final word = _options[index];
                    final isSelected = _selectedWords.contains(word);
                    final isHinted = _hintWord == word;
                    return ElevatedButton(
                      onPressed: () => _onWordTap(word),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isSelected
                            ? const Color(0xFF00796B)
                            : isHinted
                                ? Colors.amber.shade100
                                : (isDark ? Colors.white10 : Colors.grey.shade100),
                        foregroundColor: isSelected
                            ? Colors.white
                            : isHinted
                                ? Colors.amber.shade900
                                : (isDark ? Colors.white : Colors.black87),
                        elevation: isSelected || isHinted ? 3 : 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                          side: BorderSide(
                            color: isSelected
                                ? const Color(0xFF00796B)
                                : isHinted
                                    ? Colors.amber.shade700
                                    : (isDark ? Colors.white12 : Colors.grey.shade300),
                            width: isHinted ? 2.5 : 1,
                          ),
                        ),
                      ),
                      child: Text(
                        word,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
