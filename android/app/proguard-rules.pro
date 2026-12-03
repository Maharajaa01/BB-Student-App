# Flutter
-keep class io.flutter.** { *; }
-dontwarn io.flutter.embedding.**

# flutter_local_notifications: scheduled notifications are restored with Gson.
-keep class com.dexterous.** { *; }
-keep class com.google.gson.** { *; }
-keepattributes Signature
-keepattributes *Annotation*

# Google Maps
-keep class com.google.android.gms.maps.** { *; }
-keep interface com.google.android.gms.maps.** { *; }

# Firebase (phase 2: push)
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

# Play Core (deferred components are not used)
-dontwarn com.google.android.play.core.**
