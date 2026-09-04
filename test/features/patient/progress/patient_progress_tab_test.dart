import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:neuroverse_app/data/local/hive_service.dart';
import 'package:neuroverse_app/providers/app_provider.dart';
import 'package:neuroverse_app/core/models/game_session.dart';
import 'package:neuroverse_app/features/patient/progress/patient_progress_tab.dart';

class FakeHiveService extends HiveService {
  @override
  List<GameSession> getAllGameSessions() => [];
}

void main() {
  Widget createTestWidget({
    required Widget child,
    required AppProvider appProvider,
    ThemeMode themeMode = ThemeMode.light,
  }) {
    return MultiProvider(
      providers: [
        Provider<HiveService>(create: (_) => FakeHiveService()),
        ChangeNotifierProvider<AppProvider>.value(value: appProvider),
      ],
      child: MaterialApp(
        themeMode: themeMode,
        theme: ThemeData.light(),
        darkTheme: ThemeData.dark(),
        home: Scaffold(
          body: child,
        ),
      ),
    );
  }

  group('PatientProgressTab Polish Tests', () {
    testWidgets('Renders friendly empty state when no game history exists', (tester) async {
      final appProvider = AppProvider();
      appProvider.gameHistory = [];

      await tester.pumpWidget(createTestWidget(
        child: const PatientProgressTab(),
        appProvider: appProvider,
      ));
      await tester.pumpAndSettle();

      // Check header and subtitle
      expect(find.text('Analytics'), findsOneWidget);
      expect(find.text('Track your cognitive journey & daily milestones'), findsOneWidget);

      // Check empty state card
      expect(find.text('No Analytics Yet'), findsOneWidget);
      expect(find.byIcon(Icons.bar_chart_rounded), findsOneWidget);
      expect(find.textContaining('Play your first cognitive game'), findsOneWidget);
    });

    testWidgets('Renders polished header, soft streak card, summary stats, daily tracking, and game performance', (tester) async {
      final now = DateTime.now();
      final mockSession = GameSession(
        id: 'sess_1',
        gameId: 'memory_match',
        patientId: 'patient_1',
        timestamp: now,
        difficultyLevel: 3,
        score: 950,
        accuracyPercentage: 90,
        completionTimeSeconds: 42,
        mistakes: 1,
        hintsUsed: 0,
        cognitiveScore: 88.0,
      );

      final appProvider = AppProvider();
      appProvider.gameHistory = [mockSession];

      await tester.pumpWidget(createTestWidget(
        child: const PatientProgressTab(),
        appProvider: appProvider,
      ));
      await tester.pumpAndSettle();

      // Check header
      expect(find.text('Analytics'), findsOneWidget);
      expect(find.text('Track your cognitive journey & daily milestones'), findsOneWidget);

      // Check soft streak card
      expect(find.textContaining('Streak!'), findsOneWidget);
      expect(find.text('Tap to view active days & calendar'), findsOneWidget);

      // Check 3 summary stats
      expect(find.text('Total Games'), findsOneWidget);
      expect(find.text('1'), findsOneWidget); // Total games count
      expect(find.text('Avg Accuracy'), findsOneWidget);
      expect(find.text('90%'), findsWidgets); // Summary and game card
      expect(find.text('Cognitive Score'), findsOneWidget);
      expect(find.text('88.0'), findsOneWidget);

      // Check Daily Level Tracking
      expect(find.text('Daily Level Tracking'), findsOneWidget);
      expect(find.text('Daily Reset Active'), findsOneWidget);

      // Scroll down to reveal Game Performance Card
      await tester.scrollUntilVisible(find.text('Game Performance'), 200);
      expect(find.text('Game Performance'), findsOneWidget);
      expect(find.text('Memory Match'), findsWidgets);
      expect(find.text('Best: Lvl 3'), findsOneWidget);
      expect(find.text('Avg Time'), findsOneWidget);
      expect(find.text('42.0s'), findsOneWidget);
      expect(find.text('Total Plays'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    testWidgets('Tapping streak card triggers showActiveDaysDialog', (tester) async {
      final now = DateTime.now();
      final mockSession = GameSession(
        id: 'sess_1',
        gameId: 'pattern_path',
        patientId: 'patient_1',
        timestamp: now,
        difficultyLevel: 2,
        score: 800,
        accuracyPercentage: 85,
        completionTimeSeconds: 35,
        mistakes: 2,
        hintsUsed: 0,
      );

      final appProvider = AppProvider();
      appProvider.gameHistory = [mockSession];

      await tester.pumpWidget(createTestWidget(
        child: const PatientProgressTab(),
        appProvider: appProvider,
      ));
      await tester.pumpAndSettle();

      // Tap streak card
      final streakFinder = find.text('Tap to view active days & calendar');
      expect(streakFinder, findsOneWidget);
      await tester.tap(streakFinder);
      await tester.pumpAndSettle();

      // Verify Active Days dialog appears
      expect(find.text('Active Training Days'), findsOneWidget);
      expect(find.text('Awesome! Keep Training'), findsOneWidget);
    });

    testWidgets('Responsive test on narrow viewport (360x640) with zero RenderFlex overflow', (tester) async {
      tester.view.physicalSize = const Size(360 * 2.0, 640 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final now = DateTime.now();
      final sessions = [
        GameSession(
          id: 'sess_1',
          gameId: 'memory_match',
          patientId: 'patient_1',
          timestamp: now,
          difficultyLevel: 4,
          score: 1000,
          accuracyPercentage: 100,
          completionTimeSeconds: 30,
          mistakes: 0,
          hintsUsed: 0,
          cognitiveScore: 95.0,
        ),
        GameSession(
          id: 'sess_2',
          gameId: 'focus_finder',
          patientId: 'patient_1',
          timestamp: now,
          difficultyLevel: 3,
          score: 850,
          accuracyPercentage: 80,
          completionTimeSeconds: 25,
          mistakes: 1,
          hintsUsed: 0,
          cognitiveScore: 82.0,
        ),
      ];

      final appProvider = AppProvider();
      appProvider.gameHistory = sessions;

      await tester.pumpWidget(createTestWidget(
        child: const PatientProgressTab(),
        appProvider: appProvider,
      ));
      await tester.pumpAndSettle();

      // Verify no overflow
      expect(tester.takeException(), isNull);
    });
  });
}
