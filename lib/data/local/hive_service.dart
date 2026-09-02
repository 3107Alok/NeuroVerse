import 'package:hive_flutter/hive_flutter.dart';
import '../../core/models/game_session.dart';

class HiveService {
  static const String sessionBoxName = 'game_sessions';
  static const String qTableBoxName = 'q_table';
  static const String profileBoxName = 'user_profile';

  Future<void> initBoxes() async {
    await Hive.openBox(sessionBoxName);
    await Hive.openBox(qTableBoxName);
    await Hive.openBox(profileBoxName);
  }

  // --- Game Sessions ---
  Future<void> saveGameSession(GameSession session) async {
    final box = Hive.box(sessionBoxName);
    // Use the session ID as the key and store the map representation
    await box.put(session.id, session.toMap());
  }

  List<GameSession> getAllGameSessions() {
    final box = Hive.box(sessionBoxName);
    List<GameSession> sessions = [];
    for (var key in box.keys) {
      final map = Map<String, dynamic>.from(box.get(key));
      sessions.add(GameSession.fromMap(map));
    }
    // Sort by timestamp descending
    sessions.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return sessions;
  }

  Future<void> clearGameSessions() async {
    final box = Hive.box(sessionBoxName);
    await box.clear();
  }

  // --- Q-Table ---
  Future<void> saveQTable(Map<String, Map<String, double>> qTable) async {
    final box = Hive.box(qTableBoxName);
    // Convert to a format Hive can easily store (String to dynamic map)
    Map<String, dynamic> serializableTable = {};
    qTable.forEach((state, actions) {
      serializableTable[state] = actions;
    });
    await box.put('current_table', serializableTable);
  }

  Map<String, Map<String, double>> loadQTable() {
    final box = Hive.box(qTableBoxName);
    final data = box.get('current_table');
    if (data == null) return {};

    Map<String, Map<String, double>> qTable = {};
    (data as Map).forEach((state, actions) {
      Map<String, double> actionMap = {};
      (actions as Map).forEach((action, qValue) {
        actionMap[action.toString()] = (qValue as num).toDouble();
      });
      qTable[state.toString()] = actionMap;
    });
    return qTable;
  }

  // --- Profile ---
  Future<void> saveUserProfile(Map<String, dynamic> profileData) async {
    final box = Hive.box(profileBoxName);
    await box.put('profile', profileData);
  }

  Map<String, dynamic>? getUserProfile() {
    final box = Hive.box(profileBoxName);
    final data = box.get('profile');
    if (data != null) {
      return Map<String, dynamic>.from(data);
    }
    return null;
  }
}
