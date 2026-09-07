import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:neuroverse_app/providers/app_provider.dart';
import 'package:neuroverse_app/core/services/voice_service.dart';
import 'package:neuroverse_app/data/local/hive_service.dart';
import 'package:neuroverse_app/features/patient/voice/voice_mode_screen.dart';

class FakeVoiceService extends VoiceService {
  bool isListeningStarted = false;
  bool isListeningStopped = false;
  Function(String)? listeningCallback;

  @override
  Future<void> startListening(Function(String) onResult) async {
    isListeningStarted = true;
    listeningCallback = onResult;
  }

  @override
  Future<void> stopListening() async {
    isListeningStopped = true;
  }

  @override
  Future<void> stopSpeaking() async {}

  @override
  Future<void> speak(String text) async {}

  @override
  Future<void> speakKey(String audioKey, {String lang = 'hi', String? fallbackText}) async {}
}

class FakeHiveService extends HiveService {
  @override
  int getGameDifficulty(String gameId) => 1;
}

void main() {
  Widget createTestWidget({
    required Widget child,
    required AppProvider appProvider,
    FakeVoiceService? voiceService,
  }) {
    return MultiProvider(
      providers: [
        Provider<VoiceService>(create: (_) => voiceService ?? FakeVoiceService()),
        Provider<HiveService>(create: (_) => FakeHiveService()),
        ChangeNotifierProvider<AppProvider>.value(value: appProvider),
      ],
      child: MaterialApp(
        home: child,
      ),
    );
  }

  group('VoiceModeScreen Redesign Tests', () {
    testWidgets('Renders top bar with Close button, centered NeuroVerse branding, and no Help button', (tester) async {
      final appProvider = AppProvider();
      final fakeVoice = FakeVoiceService();

      await tester.pumpWidget(createTestWidget(
        child: const VoiceModeScreen(),
        appProvider: appProvider,
        voiceService: fakeVoice,
      ));
      await tester.pump();

      // Check Close button is present
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);

      // Verify top-right Help (?) icon is completely removed
      expect(find.byIcon(Icons.help_outline_rounded), findsNothing);

      // Check NeuroVerse Branding, App Icon asset, & Tagline
      expect(find.byWidgetPredicate((w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/images/app_icon.jpg'), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/images/voice_botanical_top_right.png'), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/images/voice_botanical_left.png'), findsOneWidget);
      expect(find.byWidgetPredicate((w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/images/voice_botanical_right.png'), findsOneWidget);
      expect(find.text('NeuroVerse'), findsOneWidget);
      expect(find.text('A brighter mind, a kinder tomorrow'), findsOneWidget);
    });

    testWidgets('Renders status pill, clean centered microphone, prompt section, and bottom card', (tester) async {
      final appProvider = AppProvider();
      final fakeVoice = FakeVoiceService();

      await tester.pumpWidget(createTestWidget(
        child: const VoiceModeScreen(),
        appProvider: appProvider,
        voiceService: fakeVoice,
      ));
      await tester.pump();

      // Check Status Pill
      expect(find.text('Listening...'), findsOneWidget);
      expect(find.text('Speak now, I’m here to help'), findsOneWidget);

      // Check Central Microphone Icon
      expect(find.byIcon(Icons.mic_rounded), findsOneWidget);

      // Verify "Small Questions Big Support" and heart icon are completely removed
      expect(find.byIcon(Icons.favorite_rounded), findsNothing);
      expect(find.textContaining('Small Questions'), findsNothing);

      // Check Prompt
      expect(find.text('How can I help you?'), findsOneWidget);
      expect(find.text('You can ask about games, reminders,\nyour day, or anything else.'), findsOneWidget);

      // Check Bottom Guidance Card
      expect(find.byIcon(Icons.spa_rounded), findsOneWidget);
      expect(find.text('Just speak naturally'), findsOneWidget);
    });

    testWidgets('Tapping Close button pops the screen', (tester) async {
      final appProvider = AppProvider();
      final fakeVoice = FakeVoiceService();

      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () {
                Navigator.of(ctx).push(MaterialPageRoute(
                  builder: (_) => MultiProvider(
                    providers: [
                      Provider<VoiceService>(create: (_) => fakeVoice),
                      Provider<HiveService>(create: (_) => FakeHiveService()),
                      ChangeNotifierProvider<AppProvider>.value(value: appProvider),
                    ],
                    child: const VoiceModeScreen(),
                  ),
                ));
              },
              child: const Text('Open Voice'),
            ),
          ),
        ),
      ));

      // Open VoiceModeScreen
      await tester.tap(find.text('Open Voice'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('NeuroVerse'), findsOneWidget);

      // Tap Close button
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 100));

      // Verify back on parent screen
      expect(find.text('Open Voice'), findsOneWidget);
      expect(find.text('NeuroVerse'), findsNothing);
    });

    testWidgets('Responsive test on narrow viewport (360x640) with zero RenderFlex overflow', (tester) async {
      tester.view.physicalSize = const Size(360 * 2.0, 640 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final appProvider = AppProvider();
      final fakeVoice = FakeVoiceService();

      await tester.pumpWidget(createTestWidget(
        child: const VoiceModeScreen(),
        appProvider: appProvider,
        voiceService: fakeVoice,
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Check for zero RenderFlex overflow
      expect(tester.takeException(), isNull);
    });

    testWidgets('Responsive test on small viewport (320x568) with zero RenderFlex overflow', (tester) async {
      tester.view.physicalSize = const Size(320 * 2.0, 568 * 2.0);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final appProvider = AppProvider();
      final fakeVoice = FakeVoiceService();

      await tester.pumpWidget(createTestWidget(
        child: const VoiceModeScreen(),
        appProvider: appProvider,
        voiceService: fakeVoice,
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Check for zero RenderFlex overflow
      expect(tester.takeException(), isNull);
    });
  });
}
