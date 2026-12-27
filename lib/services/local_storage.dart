import 'package:flutter/services.dart';

class LocalStorageService {
  LocalStorageService._();
  static final LocalStorageService instance = LocalStorageService._();

  static const _channel = MethodChannel('com.appruloft.pokemon_data_app/storage');

  Future<Set<String>> getFavorites() async {
    try {
      final raw = await _channel.invokeMethod<List<dynamic>>('getFavorites') ?? [];
      return raw.map((e) => e.toString()).toSet();
    } on PlatformException {
      return {};
    }
  }

  Future<void> setFavorites(Set<String> ids) async {
    try {
      await _channel.invokeMethod('setFavorites', {'ids': ids.toList()});
    } on PlatformException {
      // Ignore in widget tests without platform channel
    }
  }

  Future<int> getHighScore() async {
    try {
      return await _channel.invokeMethod<int>('getHighScore') ?? 0;
    } on PlatformException {
      return 0;
    }
  }

  Future<int> setHighScore(int score) async {
    try {
      return await _channel.invokeMethod<int>('setHighScore', {'score': score}) ?? score;
    } on PlatformException {
      return score;
    }
  }
}
