# Flutter Wrapper
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# MediaPipe
-keep class com.google.mediapipe.** { *; }
-dontwarn com.google.mediapipe.**

# CameraX
-keep class androidx.camera.** { *; }
-dontwarn androidx.camera.**

# Ignore JavaX missing classes (Annotation processors, etc)
-dontwarn javax.annotation.**
-dontwarn javax.inject.**
-dontwarn javax.lang.model.**
-dontwarn com.google.auto.value.**
-dontwarn com.google.errorprone.annotations.**
-dontwarn org.checkerframework.**
-dontwarn java.lang.ClassValue

# Kotlin
-dontwarn kotlin.reflect.**

# Google Play Core (Split Install / Deferred Components)
-dontwarn com.google.android.play.core.**

# Protobuf (Used by MediaPipe)
-keep class com.google.protobuf.** { *; }
-dontwarn com.google.protobuf.**

# Unsafe (Common in heavy libraries)
-dontwarn sun.misc.Unsafe

# Guava (Common transitive dependency)
-dontwarn com.google.common.**
-dontwarn java.lang.invoke.**
