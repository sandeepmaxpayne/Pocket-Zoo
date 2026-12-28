import 'package:flutter/services.dart';

class QuizStats {
  final int highScore;
  final int roundsPlayed;
  final int streak;
  final Set<String> missedIds;
  final Set<String> recentIds;

  const QuizStats({
    this.highScore = 0,
    this.roundsPlayed = 0,
    this.streak = 0,
    this.missedIds = const {},
    this.recentIds = const {},
  });
}

class AppSettings {
  final bool voiceEnabled;
  final double speechRate;
  final bool deepMode;
  final bool largeText;

  const AppSettings({
    this.voiceEnabled = true,
    this.speechRate = 0.92,
    this.deepMode = false,
    this.largeText = false,
  });
}

class WeeklyRevealState {
  final String? startMondayIso;
  final int maxUnlocked;
  final bool congratsShown;

  const WeeklyRevealState({
    this.startMondayIso,
    this.maxUnlocked = 1,
    this.congratsShown = false,
  });
}

class LocalStorageService {
  LocalStorageService._();
  static final LocalStorageService instance = LocalStorageService._();

  static const _channel = MethodChannel('com.appruloft.pocket_zoo/storage');

  Future<Set<String>> getFavorites() async {
    try {
      final raw = await _channel.invokeMethod<List<dynamic>>('getFavorites') ?? [];
      return raw.map((e) => e.toString()).toSet();
    } on PlatformException {
      return {};
    } on MissingPluginException {
      return {};
    }
  }

  Future<void> setFavorites(Set<String> ids) async {
    try {
      await _channel.invokeMethod('setFavorites', {'ids': ids.toList()});
    } on PlatformException {
      // Ignore in tests
    } on MissingPluginException {
      // Ignore in tests
    }
  }

  Future<Set<String>> getDiscovered() async {
    try {
      final raw = await _channel.invokeMethod<List<dynamic>>('getDiscovered') ?? [];
      return raw.map((e) => e.toString()).toSet();
    } on PlatformException {
      return {};
    } on MissingPluginException {
      return {};
    }
  }

  Future<void> setDiscovered(Set<String> ids) async {
    try {
      await _channel.invokeMethod('setDiscovered', {'ids': ids.toList()});
    } on PlatformException {
      // Ignore in tests
    } on MissingPluginException {
      // Ignore in tests
    }
  }

  Future<int> getHighScore() async {
    try {
      return await _channel.invokeMethod<int>('getHighScore') ?? 0;
    } on PlatformException {
      return 0;
    } on MissingPluginException {
      return 0;
    }
  }

  Future<int> setHighScore(int score) async {
    try {
      return await _channel.invokeMethod<int>('setHighScore', {'score': score}) ?? score;
    } on PlatformException {
      return score;
    } on MissingPluginException {
      return score;
    }
  }

  Future<QuizStats> getQuizStats() async {
    try {
      final map = await _channel.invokeMapMethod<String, dynamic>('getQuizStats');
      if (map == null) return const QuizStats();
      return QuizStats(
        highScore: (map['highScore'] as int?) ?? 0,
        roundsPlayed: (map['roundsPlayed'] as int?) ?? 0,
        streak: (map['streak'] as int?) ?? 0,
        missedIds: ((map['missedIds'] as List<dynamic>?) ?? []).map((e) => e.toString()).toSet(),
        recentIds: ((map['recentIds'] as List<dynamic>?) ?? []).map((e) => e.toString()).toSet(),
      );
    } on PlatformException {
      return const QuizStats();
    } on MissingPluginException {
      return const QuizStats();
    }
  }

  Future<int> saveQuizStats(QuizStats stats) async {
    try {
      return await _channel.invokeMethod<int>('saveQuizStats', {
            'highScore': stats.highScore,
            'roundsPlayed': stats.roundsPlayed,
            'streak': stats.streak,
            'missedIds': stats.missedIds.toList(),
            'recentIds': stats.recentIds.toList(),
          }) ??
          stats.highScore;
    } on PlatformException {
      return stats.highScore;
    } on MissingPluginException {
      return stats.highScore;
    }
  }

  Future<AppSettings> getSettings() async {
    try {
      final map = await _channel.invokeMapMethod<String, dynamic>('getSettings');
      if (map == null) return const AppSettings();
      return AppSettings(
        voiceEnabled: (map['voiceEnabled'] as bool?) ?? true,
        speechRate: ((map['speechRate'] as num?) ?? 0.92).toDouble(),
        deepMode: (map['deepMode'] as bool?) ?? false,
        largeText: (map['largeText'] as bool?) ?? false,
      );
    } on PlatformException {
      return const AppSettings();
    } on MissingPluginException {
      return const AppSettings();
    }
  }

  Future<void> saveSettings({
    bool? voiceEnabled,
    double? speechRate,
    bool? deepMode,
    bool? largeText,
  }) async {
    try {
      await _channel.invokeMethod('saveSettings', {
        if (voiceEnabled != null) 'voiceEnabled': voiceEnabled,
        if (speechRate != null) 'speechRate': speechRate,
        if (deepMode != null) 'deepMode': deepMode,
        if (largeText != null) 'largeText': largeText,
      });
    } on PlatformException {
      // Ignore in tests
    } on MissingPluginException {
      // Ignore in tests
    }
  }

  Future<WeeklyRevealState> getWeeklyRevealState() async {
    try {
      final map = await _channel.invokeMapMethod<String, dynamic>('getWeeklyRevealState');
      if (map == null) return const WeeklyRevealState();
      return WeeklyRevealState(
        startMondayIso: map['startMondayIso'] as String?,
        maxUnlocked: (map['maxUnlocked'] as int?) ?? 1,
        congratsShown: (map['congratsShown'] as bool?) ?? false,
      );
    } on PlatformException {
      return const WeeklyRevealState();
    } on MissingPluginException {
      return const WeeklyRevealState();
    }
  }

  Future<void> saveWeeklyRevealState({
    String? startMondayIso,
    int? maxUnlocked,
    bool? congratsShown,
  }) async {
    try {
      await _channel.invokeMethod('saveWeeklyRevealState', {
        if (startMondayIso != null) 'startMondayIso': startMondayIso,
        if (maxUnlocked != null) 'maxUnlocked': maxUnlocked,
        if (congratsShown != null) 'congratsShown': congratsShown,
      });
    } on PlatformException {
      // Ignore in tests
    } on MissingPluginException {
      // Ignore in tests
    }
  }
}
