import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
// ignore: depend_on_referenced_packages
import 'package:firebase_core_platform_interface/test.dart';
import 'package:neuroverse_app/core/services/voice_service.dart';
import 'package:neuroverse_app/core/services/adaptive_intelligence_service.dart';
import 'package:neuroverse_app/core/services/q_learning_service.dart';
import 'package:neuroverse_app/core/services/sync_service.dart';
import 'package:neuroverse_app/providers/app_provider.dart';
import 'package:neuroverse_app/data/local/hive_service.dart';
import 'package:neuroverse_app/core/models/game_session.dart';
import 'package:neuroverse_app/features/patient/games/memory_recall/memory_recall_screen.dart';

class MockVoiceService extends VoiceService {
  final List<String> spoken = [];

  @override
  Future<void> speakKey(String audioKey, {String lang = 'hi', String? fallbackText}) async {
    spoken.add(audioKey);
  }

  @override
  Future<void> speak(String text) async {
    spoken.add(text);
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

  @override
  int getGameDifficulty(String gameId) => 1;

  @override
  Future<void> saveGameDifficulty(String gameId, int difficulty) async {}

  @override
  List<GameSession> getAllGameSessions() => [];

  @override
  Map<String, Map<String, double>> loadQTable() => {};
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
  });

  final List<String> expected40Items = [
    'momos', 'tea_leaves', 'orchid', 'bamboo', 'traditional_house', 'waterfall', 'hills', 'hornbill',
    'red_panda', 'one_horned_rhino', 'traditional_dress', 'bamboo_basket', 'traditional_instrument', 'black_rice', 'local_fruits', 'pine_trees',
    'rhododendron', 'river', 'sunrise', 'handloom_fabric', 'fishing_basket', 'cultural_mask', 'mithun', 'clouds',
    'local_tea_cup', 'chili_peppers', 'ginger', 'lemon', 'banana_leaf', 'rice_field', 'traditional_jewellery', 'handicraft',
    'canoe', 'lotus', 'elephant', 'clouded_leopard', 'maple_leaves', 'toki_bird', 'traditional_hat', 'orange'
  ];

  test('All 40 Northeast India themed image card assets exist on disk', () {
    expect(expected40Items.length, 40);
    expect(expected40Items.toSet().length, 40); // No duplicates

    for (final item in expected40Items) {
      final file = File('assets/images/memory_cards/$item.png');
      expect(file.existsSync(), isTrue, reason: 'Missing asset file: assets/images/memory_cards/$item.png');
    }
  });

  Widget buildTestGame({required Widget child}) {
    final fakeHive = FakeHiveService();
    final qLearning = QLearningService();
    final adaptive = AdaptiveIntelligenceService(qLearning);
    final sync = SyncService(fakeHive);
    final mockVoice = MockVoiceService();
    final appProvider = AppProvider()
      ..setUserProfile('Test', '72', 'Female', 'en')
      ..setVoiceLanguage('en');

    return MultiProvider(
      providers: [
        Provider<HiveService>.value(value: fakeHive),
        Provider<AdaptiveIntelligenceService>.value(value: adaptive),
        Provider<SyncService>.value(value: sync),
        Provider<VoiceService>.value(value: mockVoice),
        ChangeNotifierProvider<AppProvider>.value(value: appProvider),
      ],
      child: MaterialApp(
        home: child,
      ),
    );
  }

  testWidgets('MemoryRecallScreen renders image cards during Memorize phase', (tester) async {
    await tester.pumpWidget(buildTestGame(child: const MemoryRecallScreen(difficulty: 1)));
    await tester.pump();

    // Verify Title & Memorize instruction
    expect(find.text('Memory Recall'), findsOneWidget);
    expect(find.text('Memorize these images:'), findsOneWidget);

    // Verify level indicator
    expect(find.text('Level 1'), findsOneWidget);

    // Level 1 should display 3 target cards
    // Verify that Image widgets are rendered
    final imageWidgets = find.byType(Image);
    expect(imageWidgets, findsNWidgets(3));

    // Verify calm observation prompt and "I'm Ready" button
    expect(find.text('Take your time to observe the images'), findsOneWidget);
    expect(find.byIcon(Icons.remove_red_eye_outlined), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'I’m Ready'), findsOneWidget);
    expect(find.byIcon(Icons.timer_outlined), findsNothing);
  });

  testWidgets('MemoryRecallScreen transitions to Recall phase and allows card selection via I’m Ready button', (tester) async {
    await tester.pumpWidget(buildTestGame(child: const MemoryRecallScreen(difficulty: 1)));
    await tester.pump();

    // In memorize phase, 3 cards are shown
    expect(find.byType(Image), findsNWidgets(3));

    // Tap "I'm Ready" to transition to recall phase
    final readyBtn = find.widgetWithText(ElevatedButton, 'I’m Ready');
    expect(readyBtn, findsOneWidget);
    await tester.tap(readyBtn);
    await tester.pumpAndSettle();

    // Now in recall phase
    expect(find.text('Select the images you saw:'), findsOneWidget);

    // GridView should now be visible with options (3 targets + 5 distractors = 8 options)
    expect(find.byType(GridView), findsOneWidget);
    final optionCards = find.byType(GestureDetector);
    expect(optionCards, findsWidgets);

    // Initially no checkmarks
    expect(find.byIcon(Icons.check_rounded), findsNothing);

    // Tap the first card
    await tester.tap(optionCards.first);
    await tester.pump();

    // Now one checkmark badge is visible
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    // Tap the first card again to deselect
    await tester.tap(optionCards.first);
    await tester.pump();

    // Checkmark is removed
    expect(find.byIcon(Icons.check_rounded), findsNothing);
  });

  testWidgets('MemoryRecallScreen Hint button highlights a target card', (tester) async {
    await tester.pumpWidget(buildTestGame(child: const MemoryRecallScreen(difficulty: 1)));
    await tester.pump();

    // Tap "I'm Ready" to enter recall phase
    final readyBtn = find.widgetWithText(ElevatedButton, 'I’m Ready');
    await tester.tap(readyBtn);
    await tester.pumpAndSettle();

    // Hint button should now be visible in AppBar
    final hintButton = find.widgetWithText(TextButton, 'Hint');
    expect(hintButton, findsOneWidget);

    // Tap Hint
    await tester.tap(hintButton);
    await tester.pump();

    // A hint badge (lightbulb) appears on one of the cards
    expect(find.byIcon(Icons.lightbulb_rounded), findsWidgets);

    // Drain the 3-second hint dismissal timer
    await tester.pump(const Duration(seconds: 4));
  });
}
