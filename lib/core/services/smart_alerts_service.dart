import 'package:cloud_firestore/cloud_firestore.dart';
import 'notification_service.dart';

class SmartAlert {
  final String title;
  final String message;
  final String severity; // 'info', 'warning', 'critical'
  final DateTime timestamp;
  final String patientId;

  SmartAlert({
    required this.title,
    required this.message,
    required this.severity,
    required this.timestamp,
    required this.patientId,
  });
}

class SmartAlertsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static DateTime? _lastCriticalNotificationTime;

  Future<List<SmartAlert>> generateAlertsForPatient(String patientId) async {
    List<SmartAlert> alerts = [];
    
    // Fetch last 10 sessions
    final snapshot = await _firestore
        .collection('users')
        .doc(patientId)
        .collection('game_sessions')
        .orderBy('timestamp', descending: true)
        .limit(10)
        .get();

    if (snapshot.docs.isEmpty) {
      alerts.add(SmartAlert(
        title: 'No Recent Activity',
        message: 'Patient has not completed any activities recently.',
        severity: 'info',
        timestamp: DateTime.now(),
        patientId: patientId,
      ));
      return alerts;
    }

    List<Map<String, dynamic>> sessions = snapshot.docs.map((doc) => doc.data()).toList();
    
    // 1. Repeated Inactivity (e.g. last session was > 3 days ago)
    DateTime? lastSessionTime;
    final rawTs = sessions.first['timestamp'];
    if (rawTs is Timestamp) {
      lastSessionTime = rawTs.toDate();
    } else if (rawTs is String) {
      lastSessionTime = DateTime.tryParse(rawTs);
    } else if (rawTs is int) {
      lastSessionTime = DateTime.fromMillisecondsSinceEpoch(rawTs);
    }
    lastSessionTime ??= DateTime.now();
    final daysSinceLastSession = DateTime.now().difference(lastSessionTime).inDays;
    
    if (daysSinceLastSession >= 3) {
      alerts.add(SmartAlert(
        title: 'Activity Gap',
        message: 'No sessions completed in the last $daysSinceLastSession days. Consider sending a reminder.',
        severity: 'warning',
        timestamp: DateTime.now(),
        patientId: patientId,
      ));
    }

    // 2. Repeated Struggle (Low accuracy across last 3 sessions)
    if (sessions.length >= 3) {
      int consecutiveLowAccuracy = 0;
      for (int i = 0; i < 3; i++) {
        if ((sessions[i]['accuracyPercentage'] ?? 100) < 50) {
          consecutiveLowAccuracy++;
        }
      }
      
      if (consecutiveLowAccuracy >= 3) {
        alerts.add(SmartAlert(
          title: 'Repeated Struggle',
          message: 'Recent gameplay performance changed. Lower accuracy observed across the last 3 activities.',
          severity: 'critical',
          timestamp: lastSessionTime,
          patientId: patientId,
        ));
        
        // Trigger Critical Notification (Throttle to once per hour)
        if (_lastCriticalNotificationTime == null || DateTime.now().difference(_lastCriticalNotificationTime!).inHours >= 1) {
          NotificationService().showNotification(
            id: patientId.hashCode,
            title: 'Critical Alert: Repeated Struggle',
            body: 'A significant performance change was detected for this patient.',
          );
          _lastCriticalNotificationTime = DateTime.now();
        }
      }
    }

    // 3. Unusual Decline (Significant drop in score between last two sessions of same game)
    if (sessions.length >= 2) {
      final latest = sessions[0];
      // find previous session of same game
      final previous = sessions.skip(1).firstWhere((s) => s['gameId'] == latest['gameId'], orElse: () => {});
      
      if (previous.isNotEmpty) {
        int latestScore = latest['score'] ?? 0;
        int previousScore = previous['score'] ?? 0;
        
        if (previousScore - latestScore > 30) {
           alerts.add(SmartAlert(
            title: 'Unusual Performance Change',
            message: 'A significant change in performance was detected in ${latest['gameCategory']}.',
            severity: 'warning',
            timestamp: lastSessionTime,
            patientId: patientId,
          ));
        }
      }
    }

    return alerts;
  }
}
