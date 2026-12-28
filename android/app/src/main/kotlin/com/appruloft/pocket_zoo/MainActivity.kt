package com.appruloft.pocket_zoo

import android.content.Context
import android.os.Bundle
import android.speech.tts.TextToSpeech
import android.speech.tts.UtteranceProgressListener
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class MainActivity : FlutterActivity(), TextToSpeech.OnInitListener {
    companion object {
        private const val STORAGE_CHANNEL = "com.appruloft.pocket_zoo/storage"
        private const val TTS_CHANNEL = "com.appruloft.pocket_zoo/tts"
        private const val PREFS_NAME = "pocket_zoo_prefs"
        private const val KEY_FAVORITES = "favorite_species"
        private const val KEY_DISCOVERED = "discovered_species"
        private const val KEY_HIGH_SCORE = "quiz_high_score"
        private const val KEY_ROUNDS_PLAYED = "quiz_rounds_played"
        private const val KEY_STREAK = "quiz_streak"
        private const val KEY_MISSED_IDS = "quiz_missed_ids"
        private const val KEY_RECENT_IDS = "quiz_recent_ids"
        private const val KEY_VOICE_ENABLED = "voice_enabled"
        private const val KEY_SPEECH_RATE = "speech_rate"
        private const val KEY_DEEP_MODE = "deep_mode_default"
        private const val KEY_LARGE_TEXT = "large_text"
        private const val KEY_WEEKLY_START_MONDAY = "weekly_start_monday"
        private const val KEY_WEEKLY_MAX_UNLOCKED = "weekly_max_unlocked"
        private const val KEY_WEEKLY_CONGRATS_SHOWN = "weekly_congrats_shown"
    }

    private var tts: TextToSpeech? = null
    private var ttsReady: Boolean = false
    private var ttsChannel: MethodChannel? = null
    private var currentSpeechRate: Float = 0.92f

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        WindowCompat.setDecorFitsSystemWindows(window, false)
        try {
            tts = TextToSpeech(applicationContext, this)
        } catch (_: Exception) {
            ttsReady = false
        }
    }

    override fun onInit(status: Int) {
        if (status == TextToSpeech.SUCCESS) {
            val engine = tts ?: return
            val res = engine.setLanguage(Locale.US)
            if (res == TextToSpeech.LANG_MISSING_DATA || res == TextToSpeech.LANG_NOT_SUPPORTED) {
                engine.language = Locale.getDefault()
            }
            engine.setSpeechRate(currentSpeechRate)
            engine.setOnUtteranceProgressListener(object : UtteranceProgressListener() {
                override fun onStart(utteranceId: String?) {
                    runOnUiThread {
                        ttsChannel?.invokeMethod("onSpeakingState", true)
                    }
                }

                override fun onDone(utteranceId: String?) {
                    runOnUiThread {
                        ttsChannel?.invokeMethod("onSpeakingState", false)
                    }
                }

                @Deprecated("Deprecated in Java")
                override fun onError(utteranceId: String?) {
                    runOnUiThread {
                        ttsChannel?.invokeMethod("onSpeakingState", false)
                    }
                }
            })
            ttsReady = true
        } else {
            ttsReady = false
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        currentSpeechRate = prefs.getFloat(KEY_SPEECH_RATE, 0.92f)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, STORAGE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getFavorites" -> {
                        val set = prefs.getStringSet(KEY_FAVORITES, emptySet()) ?: emptySet()
                        result.success(set.toList())
                    }
                    "setFavorites" -> {
                        val ids = call.argument<List<String>>("ids") ?: emptyList()
                        prefs.edit().putStringSet(KEY_FAVORITES, ids.toSet()).apply()
                        result.success(true)
                    }
                    "getDiscovered" -> {
                        val set = prefs.getStringSet(KEY_DISCOVERED, emptySet()) ?: emptySet()
                        result.success(set.toList())
                    }
                    "setDiscovered" -> {
                        val ids = call.argument<List<String>>("ids") ?: emptyList()
                        prefs.edit().putStringSet(KEY_DISCOVERED, ids.toSet()).apply()
                        result.success(true)
                    }
                    "getHighScore" -> result.success(prefs.getInt(KEY_HIGH_SCORE, 0))
                    "setHighScore" -> {
                        val score = call.argument<Int>("score") ?: 0
                        val best = maxOf(score, prefs.getInt(KEY_HIGH_SCORE, 0))
                        prefs.edit().putInt(KEY_HIGH_SCORE, best).apply()
                        result.success(best)
                    }
                    "getQuizStats" -> {
                        result.success(
                            mapOf(
                                "highScore" to prefs.getInt(KEY_HIGH_SCORE, 0),
                                "roundsPlayed" to prefs.getInt(KEY_ROUNDS_PLAYED, 0),
                                "streak" to prefs.getInt(KEY_STREAK, 0),
                                "missedIds" to (prefs.getStringSet(KEY_MISSED_IDS, emptySet()) ?: emptySet()).toList(),
                                "recentIds" to (prefs.getStringSet(KEY_RECENT_IDS, emptySet()) ?: emptySet()).toList(),
                            )
                        )
                    }
                    "saveQuizStats" -> {
                        val highScore = maxOf(call.argument<Int>("highScore") ?: 0, prefs.getInt(KEY_HIGH_SCORE, 0))
                        val rounds = call.argument<Int>("roundsPlayed") ?: prefs.getInt(KEY_ROUNDS_PLAYED, 0)
                        val streak = call.argument<Int>("streak") ?: prefs.getInt(KEY_STREAK, 0)
                        val missed = call.argument<List<String>>("missedIds") ?: emptyList()
                        val recent = call.argument<List<String>>("recentIds") ?: emptyList()
                        prefs.edit()
                            .putInt(KEY_HIGH_SCORE, highScore)
                            .putInt(KEY_ROUNDS_PLAYED, rounds)
                            .putInt(KEY_STREAK, streak)
                            .putStringSet(KEY_MISSED_IDS, missed.toSet())
                            .putStringSet(KEY_RECENT_IDS, recent.toSet())
                            .apply()
                        result.success(highScore)
                    }
                    "getSettings" -> {
                        result.success(
                            mapOf(
                                "voiceEnabled" to prefs.getBoolean(KEY_VOICE_ENABLED, true),
                                "speechRate" to prefs.getFloat(KEY_SPEECH_RATE, 0.92f).toDouble(),
                                "deepMode" to prefs.getBoolean(KEY_DEEP_MODE, false),
                                "largeText" to prefs.getBoolean(KEY_LARGE_TEXT, false),
                            )
                        )
                    }
                    "saveSettings" -> {
                        val editor = prefs.edit()
                        call.argument<Boolean>("voiceEnabled")?.let { editor.putBoolean(KEY_VOICE_ENABLED, it) }
                        call.argument<Double>("speechRate")?.let {
                            currentSpeechRate = it.toFloat().coerceIn(0.6f, 1.3f)
                            editor.putFloat(KEY_SPEECH_RATE, currentSpeechRate)
                            tts?.setSpeechRate(currentSpeechRate)
                        }
                        call.argument<Boolean>("deepMode")?.let { editor.putBoolean(KEY_DEEP_MODE, it) }
                        call.argument<Boolean>("largeText")?.let { editor.putBoolean(KEY_LARGE_TEXT, it) }
                        editor.apply()
                        result.success(true)
                    }
                    "getWeeklyRevealState" -> {
                        result.success(
                            mapOf(
                                "startMondayIso" to prefs.getString(KEY_WEEKLY_START_MONDAY, null),
                                "maxUnlocked" to prefs.getInt(KEY_WEEKLY_MAX_UNLOCKED, 1),
                                "congratsShown" to prefs.getBoolean(KEY_WEEKLY_CONGRATS_SHOWN, false),
                            )
                        )
                    }
                    "saveWeeklyRevealState" -> {
                        val editor = prefs.edit()
                        call.argument<String>("startMondayIso")?.let {
                            if (it.isNotBlank()) editor.putString(KEY_WEEKLY_START_MONDAY, it)
                        }
                        call.argument<Int>("maxUnlocked")?.let {
                            val current = prefs.getInt(KEY_WEEKLY_MAX_UNLOCKED, 1)
                            editor.putInt(KEY_WEEKLY_MAX_UNLOCKED, maxOf(current, it).coerceIn(1, 50))
                        }
                        call.argument<Boolean>("congratsShown")?.let {
                            editor.putBoolean(KEY_WEEKLY_CONGRATS_SHOWN, it)
                        }
                        editor.apply()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }

        ttsChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, TTS_CHANNEL)
        ttsChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "isAvailable" -> result.success(ttsReady)
                "speak" -> {
                    val text = call.argument<String>("text") ?: ""
                    val rate = call.argument<Double>("rate")?.toFloat() ?: currentSpeechRate
                    if (!ttsReady || text.isBlank()) {
                        result.success(false)
                    } else {
                        try {
                            tts?.setSpeechRate(rate.coerceIn(0.6f, 1.3f))
                            val params = Bundle()
                            val res = tts?.speak(
                                text,
                                TextToSpeech.QUEUE_FLUSH,
                                params,
                                "pocket_zoo_${System.currentTimeMillis()}"
                            )
                            result.success(res == TextToSpeech.SUCCESS)
                        } catch (_: Exception) {
                            result.success(false)
                        }
                    }
                }
                "stop" -> {
                    try {
                        tts?.stop()
                    } catch (_: Exception) {
                    }
                    ttsChannel?.invokeMethod("onSpeakingState", false)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onPause() {
        super.onPause()
        try {
            tts?.stop()
        } catch (_: Exception) {
        }
    }

    override fun onDestroy() {
        try {
            tts?.stop()
            tts?.shutdown()
        } catch (_: Exception) {
        }
        tts = null
        ttsChannel = null
        super.onDestroy()
    }
}
