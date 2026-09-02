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
  
  // Game Progress State
  List<GameSession> gameHistory = [];
  final HiveService? _hiveService;

  AppProvider({HiveService? hiveService}) : _hiveService = hiveService {
    if (_hiveService != null) {
      loadProgress();
    }
  }

  void loadProgress() {
    if (_hiveService == null) return;
    gameHistory = _hiveService!.getAllGameSessions();
    notifyListeners();
  }

  Future<void> clearProgress() async {
    if (_hiveService == null) return;
    await _hiveService!.clearGameSessions();
    gameHistory.clear();
    notifyListeners();
  }

  void setRole(String role) {
    currentUserRole = role;
    notifyListeners();
  }

  void toggleTheme() {
    isDarkMode = !isDarkMode;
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
