-keep class com.melika.nekaseda.** { *; }
-keep class com.ryanheise.audioservice.** { *; }
-keep class androidx.media.** { *; }
-dontwarn com.ryanheise.**
-keep class * implements io.flutter.embedding.engine.plugins.FlutterPlugin { *; }
-keep class io.flutter.** { *; }

# Flutter Play Core (deferred components) - prevent R8 removal
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**