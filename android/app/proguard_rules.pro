# Flutter
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# SLF4J (fix)
-keep class org.slf4j.** { *; }
-dontwarn org.slf4j.**
-dontwarn org.slf4j.impl.StaticLoggerBinder

# WebView (safe)
-dontwarn com.google.android.webkit.**

# Attributes
-keepattributes *Annotation*
-keepattributes SourceFile,LineNumberTable