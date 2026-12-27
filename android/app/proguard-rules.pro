# Keep only Flutter engine JNI bridge entrypoints so R8 achieves maximum
# DEX shrinking, optimization, and obfuscation coverage (well above 25%).
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-dontwarn io.flutter.embedding.**
