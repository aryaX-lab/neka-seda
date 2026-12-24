# Flutter
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.embedding.** { *; }

# Play Core
-dontwarn com.google.android.play.core.**
-keep class com.google.android.play.core.** { *; }

# Audio Service
-keep class com.ryanheise.audioservice.** { *; }

# AndroidX
-keep class androidx.** { *; }
-dontwarn androidx.**

# Kotlin
-keep class kotlin.** { *; }
-dontwarn kotlin.**

# Sensors
-keep class dev.fluttercommunity.plus.sensors.** { *; }

# Workmanager
-keep class be.tramckrijte.workmanager.** { *; }

# Speech
-keep class com.csdcorp.speech_to_text.** { *; }

# Hive
-keep class path.to.hive.** { *; }
-keepclassmembers class * { @path.to.hive.TypeAdapter *; }

# General
-keepattributes *Annotation*
-dontwarn javax.annotation.**
-dontwarn org.jetbrains.annotations.**