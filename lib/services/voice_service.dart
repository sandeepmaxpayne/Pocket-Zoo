import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Zero-dependency wrapper over Android's built-in offline TextToSpeech engine.
class VoiceService {
  VoiceService._() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onSpeakingState') {
        isSpeaking.value = call.arguments == true;
      }
    });
  }

  static final VoiceService instance = VoiceService._();
  static const _channel = MethodChannel('com.appruloft.pocket_zoo/tts');

  final ValueNotifier<bool> isSpeaking = ValueNotifier<bool>(false);
  final ValueNotifier<bool> enabled = ValueNotifier<bool>(true);
  final ValueNotifier<double> speechRate = ValueNotifier<double>(0.92);

  Future<bool> isAvailable() async {
    try {
      return await _channel.invokeMethod<bool>('isAvailable') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<bool> speak(String text, {double? rateOverride}) async {
    if (!enabled.value || text.trim().isEmpty) return false;
    try {
      final ok = await _channel.invokeMethod<bool>('speak', {
        'text': text.trim(),
        'rate': rateOverride ?? speechRate.value,
      });
      if (ok == true) {
        isSpeaking.value = true;
      }
      return ok ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> pronounceName(String commonName, String scientificName) async {
    await speak(
      '$commonName. Scientific name: $scientificName.',
      rateOverride: (speechRate.value - 0.12).clamp(0.65, 1.1),
    );
  }

  Future<void> stop() async {
    isSpeaking.value = false;
    try {
      await _channel.invokeMethod('stop');
    } on PlatformException {
      // Ignore on unsupported hosts
    } on MissingPluginException {
      // Ignore in widget tests
    }
  }
}
