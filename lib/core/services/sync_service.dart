import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/game_session.dart';
import '../../data/local/hive_service.dart';
import '../../data/remote/firestore_service.dart';

class SyncService {
  final HiveService _hiveService;
  final FirestoreService _firestoreService = FirestoreService();

  SyncService(this._hiveService);

  /// Synchronizes local game sessions to Firebase Firestore.
  /// Returns true if successful, false if offline or error.
  Future<bool> syncLocalDataToCloud() async {
    debugPrint("Starting sync process...");
    try {
      List<GameSession> allSessions = _hiveService.getAllGameSessions();
      for (var session in allSessions) {
        await _firestoreService.syncGameSession(session);
      }
      
      // Also sync QTable
      Map<String, dynamic> qTable = _hiveService.loadQTable();
      if (qTable.isNotEmpty) {
        await _firestoreService.saveQTable(qTable);
      }

      debugPrint("Sync complete successfully.");
      return true;
    } catch (e) {
      debugPrint("Sync failed: $e");
      return false;
    }
  }

  /// Restores game sessions from Firestore to local Hive on login.
  Future<bool> restoreDataFromCloud(String patientId) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(patientId)
          .collection('game_sessions')
          .orderBy('timestamp', descending: true)
          .get()
          .timeout(const Duration(seconds: 4));

      for (var doc in snapshot.docs) {
        final data = doc.data();
        final session = GameSession.fromMap(data);
        await _hiveService.saveGameSession(session);
      }
      debugPrint("Successfully restored ${snapshot.docs.length} sessions from cloud.");
      return true;
    } catch (e) {
      debugPrint("Cloud restore skipped or failed: $e");
      return false;
    }
  }
}
