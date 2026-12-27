package com.appruloft.pokemon_data_app

import android.content.Context
import android.os.Bundle
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "com.appruloft.pokemon_data_app/storage"
        private const val PREFS_NAME = "pocket_zoo_prefs"
        private const val KEY_FAVORITES = "favorite_species"
        private const val KEY_HIGH_SCORE = "quiz_high_score"
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        WindowCompat.setDecorFitsSystemWindows(window, false)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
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
                    "getHighScore" -> result.success(prefs.getInt(KEY_HIGH_SCORE, 0))
                    "setHighScore" -> {
                        val score = call.argument<Int>("score") ?: 0
                        val best = maxOf(score, prefs.getInt(KEY_HIGH_SCORE, 0))
                        prefs.edit().putInt(KEY_HIGH_SCORE, best).apply()
                        result.success(best)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
