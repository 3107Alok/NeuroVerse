import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:neuroverse_app/core/services/voice_service.dart';
import 'package:neuroverse_app/providers/app_provider.dart';
import 'package:neuroverse_app/data/local/hive_service.dart';
import 'package:neuroverse_app/features/patient/games/focus_finder/focus_finder_screen.dart';
import 'package:neuroverse_app/features/patient/games/memory_recall/memory_recall_screen.dart';
import 'package:neuroverse_app/features/patient/games/memory_match/memory_match_screen.dart';
import 'package:neuroverse_app/features/patient/games/pattern_path/pattern_path_screen.dart';

class MockVoiceService extends VoiceService {
  final List<Map<String, dynamic>> spokenCalls = [];

  @override
  Future<void> speakKey(String audioKey, {String lang = 'hi', String? fallbackText}) async {
    spokenCalls.add({
      'audioKey': audioKey,
      'lang': lang,
      'fallbackText': fallbackText,
    });
  }

  @override
  Future<void> speak(String text) async {
    spokenCalls.add({
      'speakText': text,
    });
  }

  @override
  Future<void> stopSpeaking() async {}
}

class FakeHiveService extends HiveService {
  final Map<String, dynamic> _profile = {};

  @override
  Map<String, dynamic>? getUserProfile() => _profile.isEmpty ? null : _profile;

  @override
  Future<void> saveUserProfile(Map<String, dynamic> profileData) async {
    _profile.addAll(profileData);
  }
}

void main() {
  Widget buildTestGame({
    required Widget game,
    required MockVoiceService mockVoice,
    String language = 'en',
    String? voiceLanguage,
  }) {
    final appProvider = AppProvider()
      ..setUserProfile('Test User', '70', 'Female', language)
      ..setVoiceLanguage(voiceLanguage ?? language);

    return MultiProvider(
      providers: [
        Provider<HiveService>(create: (_) => FakeHiveService()),
        ChangeNotifierProvider<AppProvider>.value(value: appProvider),
        Provider<VoiceService>.value(value: mockVoice),
      ],
      child: MaterialApp(
        home: game,
      ),
    );
  }

  group('Game-Start Voice Instructions: Focus Finder & Memory Recall', () {
    testWidgets('Focus Finder triggers initial voice instruction on game start (English)', (tester) async {
      final mockVoice = MockVoiceService();

      await tester.pumpWidget(
        buildTestGame(
          game: const FocusFinderScreen(difficulty: 1),
          mockVoice: mockVoice,
          language: 'en',
        ),
      );
      await tester.pump(); // allow postFrameCallback to execute

      expect(mockVoice.spokenCalls.length, 1);
      final call = mockVoice.spokenCalls.first;
      expect(call['audioKey'], 'focus_find');
      expect(call['lang'], 'en');
      expect(call['fallbackText'], 'Find the odd one out.');

      // Verify game is rendered and fully functional
      expect(find.text('Find the Odd One Out'), findsOneWidget);
      expect(find.text('Spot the single unique symbol among the group'), findsOneWidget);
    });

    testWidgets('Focus Finder triggers localized voice instruction on game start (Hindi)', (tester) async {
      final mockVoice = MockVoiceService();

      await tester.pumpWidget(
        buildTestGame(
          game: const FocusFinderScreen(difficulty: 1),
          mockVoice: mockVoice,
          language: 'hi',
        ),
      );
      await tester.pump();

      expect(mockVoice.spokenCalls.length, 1);
      final call = mockVoice.spokenCalls.first;
      expect(call['audioKey'], 'focus_find');
      expect(call['lang'], 'hi');
      expect(call['fallbackText'], 'अलग चित्र खोजें');
    });

    testWidgets('Memory Recall triggers initial voice instruction on game start (English)', (tester) async {
      final mockVoice = MockVoiceService();

      await tester.pumpWidget(
        buildTestGame(
          game: const MemoryRecallScreen(difficulty: 1),
          mockVoice: mockVoice,
          language: 'en',
        ),
      );
      await tester.pump(); // allow postFrameCallback to execute

      expect(mockVoice.spokenCalls.length, 1);
      final call = mockVoice.spokenCalls.first;
      expect(call['audioKey'], 'recall_words');
      expect(call['lang'], 'en');
      expect(call['fallbackText'], 'Memorize these words.');

      // Verify game is rendered in memorize phase with timer running
      expect(find.text('Memorize these words:'), findsOneWidget);
      expect(find.textContaining('Memorize:'), findsOneWidget);
    });

    testWidgets('Memory Recall triggers localized voice instruction on game start (Hindi)', (tester) async {
      final mockVoice = MockVoiceService();

      await tester.pumpWidget(
        buildTestGame(
          game: const MemoryRecallScreen(difficulty: 1),
          mockVoice: mockVoice,
          language: 'hi',
        ),
      );
      await tester.pump();

      expect(mockVoice.spokenCalls.length, 1);
      final call = mockVoice.spokenCalls.first;
      expect(call['audioKey'], 'recall_words');
      expect(call['lang'], 'hi');
      expect(call['fallbackText'], 'इन शब्दों को याद रखें');
    });

    testWidgets('Voice instructions do not interfere with Memory Recall countdown and transition', (tester) async {
      final mockVoice = MockVoiceService();

      await tester.pumpWidget(
        buildTestGame(
          game: const MemoryRecallScreen(difficulty: 1),
          mockVoice: mockVoice,
          language: 'en',
        ),
      );
      await tester.pump();

      // Initial voice was triggered
      expect(mockVoice.spokenCalls.length, 1);

      // Advance timer by 6 seconds to complete memorize phase
      await tester.pump(const Duration(seconds: 6));

      // Should seamlessly transition to selection phase
      expect(find.text('Select the words you saw:'), findsOneWidget);
    });
  });

  group('Preservation: Memory Match and Pattern Path working voice behavior', () {
    testWidgets('Memory Match triggers match_find voice instruction', (tester) async {
      final mockVoice = MockVoiceService();

      await tester.pumpWidget(
        buildTestGame(
          game: const MemoryMatchScreen(difficulty: 1),
          mockVoice: mockVoice,
          language: 'en',
        ),
      );
      await tester.pump();

      expect(mockVoice.spokenCalls.length, 1);
      final call = mockVoice.spokenCalls.first;
      expect(call['audioKey'], 'match_find');
      expect(call['fallbackText'], 'Find all the matching pairs!');
    });

    testWidgets('Pattern Path triggers pattern_watch voice instruction', (tester) async {
      final mockVoice = MockVoiceService();

      await tester.pumpWidget(
        buildTestGame(
          game: const PatternPathScreen(difficulty: 1),
          mockVoice: mockVoice,
          language: 'en',
        ),
      );
      await tester.pump();

      expect(mockVoice.spokenCalls.length, 1);
      final call = mockVoice.spokenCalls.first;
      expect(call['audioKey'], 'pattern_watch');
      expect(call['fallbackText'], 'Watch the pattern closely.');

      // Drain sequence timer
      await tester.pump(const Duration(seconds: 4));
    });
  });
}
