import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'app/app.dart';
import 'providers/app_provider.dart';

// Services
import 'data/local/hive_service.dart' as app_hive;
import 'core/services/q_learning_service.dart';
import 'core/services/adaptive_intelligence_service.dart';
import 'data/remote/firebase_auth_service.dart';
import 'data/remote/firestore_service.dart';
import 'core/services/sync_service.dart';
import 'core/services/voice_service.dart';
import 'core/services/reminder_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/firebase_link_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Init Firebase
  await Firebase.initializeApp();

  // Force portrait mode
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize Hive
  await Hive.initFlutter();
  final hiveService = app_hive.HiveService();
  await hiveService.initBoxes();

  // Initialize Services
  final qLearningService = QLearningService();
  // TODO: Load Q-Table from hive into qLearningService.qTable
  
  final adaptiveService = AdaptiveIntelligenceService(qLearningService);
  final firestoreService = FirestoreService();
  final authService = FirebaseAuthService();
  final syncService = SyncService(hiveService);
  
  final voiceService = VoiceService();
  await voiceService.init();
  
  final reminderService = ReminderService();
  await reminderService.init();
  
  final notificationService = NotificationService();
  await notificationService.init();
  
  final firebaseLinkService = FirebaseLinkService(notificationService);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppProvider(hiveService: hiveService)),
        Provider<app_hive.HiveService>.value(value: hiveService),
        Provider<QLearningService>.value(value: qLearningService),
        Provider<AdaptiveIntelligenceService>.value(value: adaptiveService),
        Provider<FirestoreService>.value(value: firestoreService),
        Provider<FirebaseAuthService>.value(value: authService),
        Provider<SyncService>.value(value: syncService),
        Provider<VoiceService>.value(value: voiceService),
        Provider<ReminderService>.value(value: reminderService),
        Provider<NotificationService>.value(value: notificationService),
        Provider<FirebaseLinkService>.value(value: firebaseLinkService),
      ],
      child: const NeuroVerseApp(),
    ),
  );
}
