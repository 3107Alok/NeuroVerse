class GameSession {
  final String id;
  final String gameId;
  final String patientId;
  final DateTime timestamp;
  final int difficultyLevel;
  final int score;
  final int accuracyPercentage;
  final int completionTimeSeconds;
  final int mistakes;
  final int hintsUsed;
  final bool isCompleted;
  
  // Advanced Analytics Fields
  final double? reactionTimeAverageMs;
  final double? cognitiveScore;
  final String? sessionMood;
  final String? gameCategory;

  GameSession({
    required this.id,
    required this.gameId,
    required this.patientId,
    required this.timestamp,
    required this.difficultyLevel,
    required this.score,
    required this.accuracyPercentage,
    required this.completionTimeSeconds,
    required this.mistakes,
    required this.hintsUsed,
    this.isCompleted = true,
    this.reactionTimeAverageMs,
    this.cognitiveScore,
    this.sessionMood,
    this.gameCategory,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'gameId': gameId,
      'patientId': patientId,
      'timestamp': timestamp.toIso8601String(),
      'difficultyLevel': difficultyLevel,
      'score': score,
      'accuracyPercentage': accuracyPercentage,
      'completionTimeSeconds': completionTimeSeconds,
      'mistakes': mistakes,
      'hintsUsed': hintsUsed,
      'isCompleted': isCompleted,
      'reactionTimeAverageMs': reactionTimeAverageMs,
      'cognitiveScore': cognitiveScore,
      'sessionMood': sessionMood,
      'gameCategory': gameCategory,
    };
  }

  factory GameSession.fromMap(Map<String, dynamic> map) {
    return GameSession(
      id: map['id'],
      gameId: map['gameId'],
      patientId: map['patientId'],
      timestamp: DateTime.parse(map['timestamp']),
      difficultyLevel: map['difficultyLevel'],
      score: map['score'],
      accuracyPercentage: map['accuracyPercentage'],
      completionTimeSeconds: map['completionTimeSeconds'],
      mistakes: map['mistakes'],
      hintsUsed: map['hintsUsed'],
      isCompleted: map['isCompleted'] ?? true,
      reactionTimeAverageMs: map['reactionTimeAverageMs']?.toDouble(),
      cognitiveScore: map['cognitiveScore']?.toDouble(),
      sessionMood: map['sessionMood'],
      gameCategory: map['gameCategory'],
    );
  }
}
