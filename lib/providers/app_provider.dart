import 'package:flutter/foundation.dart';
import '../core/models/game_session.dart';
import '../data/local/hive_service.dart';
class AppProvider extends ChangeNotifier {
  String? currentUserRole; // 'patient', 'caregiver', 'admin'
  String? userName;
  String? userAge;
  String? userGender;
  String? userLanguage;
  String? caretakerName;
  bool isDarkMode = false;
  bool isDataSynced = true; // Sync state: true = Green (synced), false = Orange (pending)
  
  // Notification & Alert preferences
  bool dailySummaries = true;
  bool criticalAlerts = true;
  bool inactivityReminders = true;

  // Game Progress State
  List<GameSession> gameHistory = [];
  final HiveService? _hiveService;

  AppProvider({HiveService? hiveService}) : _hiveService = hiveService {
    if (_hiveService != null) {
      loadProfile();
      loadProgress();
      loadSettings();
    }
  }

  void loadProfile() {
    final hive = _hiveService;
    if (hive == null) return;
    final profile = hive.getUserProfile();
    if (profile != null) {
      userName = profile['name']?.toString();
      userAge = profile['age']?.toString();
      userGender = profile['gender']?.toString();
      userLanguage = profile['language']?.toString() ?? 'English';
      caretakerName = profile['caretakerName']?.toString();
      currentUserRole = profile['role']?.toString();
      notifyListeners();
    }
  }

  void loadProgress() {
    final hive = _hiveService;
    if (hive == null) return;
    gameHistory = hive.getAllGameSessions();
    notifyListeners();
  }

  void loadSettings() {
    final hive = _hiveService;
    if (hive == null) return;
    isDarkMode = hive.getSetting<bool>('dark_mode', false);
    dailySummaries = hive.getSetting<bool>('notif_daily_summary', true);
    criticalAlerts = hive.getSetting<bool>('notif_critical_alerts', true);
    inactivityReminders = hive.getSetting<bool>('notif_inactivity', true);
    notifyListeners();
  }

  Future<void> clearProgress() async {
    final hive = _hiveService;
    if (hive == null) return;
    await hive.clearGameSessions();
    gameHistory.clear();
    notifyListeners();
  }

  void setRole(String role) {
    currentUserRole = role;
    notifyListeners();
  }

  void setSyncStatus(bool synced) {
    isDataSynced = synced;
    notifyListeners();
  }

  void toggleTheme() {
    isDarkMode = !isDarkMode;
    _hiveService?.saveSetting('dark_mode', isDarkMode);
    notifyListeners();
  }

  void setDarkMode(bool value) {
    isDarkMode = value;
    _hiveService?.saveSetting('dark_mode', isDarkMode);
    notifyListeners();
  }

  void setDailySummaries(bool value) {
    dailySummaries = value;
    _hiveService?.saveSetting('notif_daily_summary', value);
    notifyListeners();
  }

  void setCriticalAlerts(bool value) {
    criticalAlerts = value;
    _hiveService?.saveSetting('notif_critical_alerts', value);
    notifyListeners();
  }

  void setInactivityReminders(bool value) {
    inactivityReminders = value;
    _hiveService?.saveSetting('notif_inactivity', value);
    notifyListeners();
  }

  void setUserProfile(String name, String age, String gender, String language, {String? caretakerName}) {
    userName = name;
    userAge = age;
    userGender = gender;
    userLanguage = language;
    if (caretakerName != null) {
      this.caretakerName = caretakerName;
    }
    notifyListeners();
  }
}
