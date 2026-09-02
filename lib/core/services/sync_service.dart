import 'package:flutter/foundation.dart';
import '../models/game_session.dart';
import '../../data/local/hive_service.dart';
import '../../data/remote/firestore_service.dart';

class SyncService {
  final HiveService _hiveService;
  final FirestoreService _firestoreService = FirestoreService();

  SyncService(this._hiveService);

  /// Synchronizes local game sessions to Firebase Firestore.
  Future<void> syncLocalDataToCloud() async {
    debugPrint("Starting sync process...");
    
    // In a real app, you would check internet connectivity first using connectivity_plus
    bool hasInternet = true; 

    if (hasInternet) {
      try {
        List<GameSession> allSessions = _hiveService.getAllGameSessions();
        // In a real app, only sync those that haven't been synced (e.g. tracking isSynced locally). 
        // For prototype, sync all.
        for (var session in allSessions) {
          await _firestoreService.syncGameSession(session);
        }
        
        // Also sync QTable
        Map<String, dynamic> qTable = _hiveService.loadQTable();
        if (qTable.isNotEmpty) {
          await _firestoreService.saveQTable(qTable);
        }

        debugPrint("Sync complete.");
      } catch (e) {
        debugPrint("Sync failed: $e");
      }
    } else {
      debugPrint("No internet. Sync aborted.");
    }
  }
}
