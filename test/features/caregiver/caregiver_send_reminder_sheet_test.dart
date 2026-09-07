import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:neuroverse_app/providers/app_provider.dart';
import 'package:neuroverse_app/data/local/hive_service.dart';
import 'package:neuroverse_app/features/caregiver/overview/caregiver_main_screen.dart';

import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_core_platform_interface/test.dart';

class FakeHiveService extends HiveService {
  final Map<String, dynamic> _profile = {};

  @override
  Future<void> saveUserProfile(Map<String, dynamic> profileData) async {
    _profile.addAll(profileData);
  }

  @override
  Map<String, dynamic>? getUserProfile() {
    return _profile.isEmpty ? null : _profile;
  }
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    setupFirebaseCoreMocks();
    await Firebase.initializeApp();
  });
  Widget createTestWidget({
    List<String> patients = const ['patient_alpha', 'patient_beta'],
    ThemeMode themeMode = ThemeMode.light,
  }) {
    return MultiProvider(
      providers: [
        Provider<HiveService>(create: (_) => FakeHiveService()),
        ChangeNotifierProvider<AppProvider>(create: (_) => AppProvider()),
      ],
      child: MaterialApp(
        themeMode: themeMode,
        theme: ThemeData.light(),
        darkTheme: ThemeData.dark(),
        home: CaregiverMainScreen(
          initialPatients: patients,
          initialPendingCount: 0,
        ),
      ),
    );
  }

  Future<void> openNotificationSheet(WidgetTester tester) async {
    tester.view.physicalSize = const Size(450, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(createTestWidget());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final actionCard = find.text('Send Patient Game Reminder');
    await tester.scrollUntilVisible(
      actionCard,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();

    await tester.tap(actionCard);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }

  group('Caregiver Send Reminder Type Selector Tests', () {
    testWidgets(
      'Renders REMINDER TYPE selector with Daily Activities, Medicine, and Hydration',
      (tester) async {
        await openNotificationSheet(tester);

        expect(find.text('REMINDER TYPE'), findsOneWidget);
        expect(find.text('Daily Activities'), findsOneWidget);
        expect(find.text('Medicine 💊'), findsOneWidget);
        expect(find.text('Hydration 💧'), findsOneWidget);
      },
    );

    testWidgets(
      'Defaults to Daily Activities and renders preset titles and message body',
      (tester) async {
        await openNotificationSheet(tester);

        expect(find.text('NOTIFICATION TITLE / PRESET'), findsOneWidget);
        expect(find.text('MESSAGE BODY'), findsOneWidget);
        expect(find.text('High Priority Notification'), findsOneWidget);
        expect(find.text('Send Notification (2)'), findsOneWidget);
      },
    );

    testWidgets(
      'Switching to Medicine reveals medicine fields and updates CTA button',
      (tester) async {
        await openNotificationSheet(tester);

        // Tap Medicine tab
        await tester.tap(find.text('Medicine 💊'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        // Check medicine fields
        expect(find.text('MEDICINE NAME'), findsOneWidget);
        expect(find.text('DOSE / QUANTITY'), findsOneWidget);
        expect(find.text('MEAL TIMING'), findsOneWidget);
        expect(find.text('START DATE'), findsOneWidget);
        expect(find.text('REMINDER TIME'), findsOneWidget);
        expect(find.text('REPEAT GAP'), findsOneWidget);
        expect(find.text('END DATE'), findsOneWidget);

        // Button should update
        expect(find.text('Schedule Medicine (2)'), findsOneWidget);
      },
    );

    testWidgets(
      'Switching to Hydration reveals water quantity and hydration fields',
      (tester) async {
        await openNotificationSheet(tester);

        // Tap Hydration tab
        await tester.tap(find.text('Hydration 💧'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 200));

        // Check hydration fields
        expect(find.text('WATER QUANTITY'), findsOneWidget);
        expect(find.text('START DATE'), findsOneWidget);
        expect(find.text('FIRST REMINDER TIME'), findsOneWidget);
        expect(find.text('REPEAT GAP'), findsOneWidget);
        expect(find.text('END DATE'), findsOneWidget);

        // Button should update
        expect(find.text('Schedule Hydration (2)'), findsOneWidget);
      },
    );
  });
}
