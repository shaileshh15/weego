# Add project specific ProGuard rules here.
# You can control the set of applied configuration files using the
# proguardFiles setting in build.gradle.

# Keep Flutter and Dart related classes
-keep class io.flutter.** { *; }
-keep class com.google.android.gms.maps.** { *; }
-keep class androidx.lifecycle.** { *; }

# Google Maps - Enhanced rules
-keep class com.google.android.gms.maps.** { *; }
-keep interface com.google.android.gms.maps.** { *; }
-keep class com.google.android.gms.common.** { *; }
-keep class com.google.android.gms.location.** { *; }
-keep class com.google.android.gms.tasks.** { *; }
-dontwarn com.google.android.gms.**

# Google Maps Services  
-keep class com.google.maps.** { *; }
-dontwarn com.google.maps.**

# Google Navigation SDK
-keep class com.google.android.libraries.navigation.** { *; }
-keep interface com.google.android.libraries.navigation.** { *; }
-dontwarn com.google.android.libraries.navigation.**

# Keep native methods
-keepclasseswithmembernames class * {
    native <methods>;
}

# Keep Parcelable implementations
-keep class * implements android.os.Parcelable {
    public static final android.os.Parcelable$Creator *;
}

# Geolocator plugin
-keep class com.baseflow.geolocator.** { *; }

# Google Play Services
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**

# Flutter plugins
-keep class io.flutter.plugins.** { *; }

# WebSocket channel
-keep class io.flutter.plugins.webviewflutter.** { *; }

# Keep all classes that might be used by Flutter plugins
-keep class * extends io.flutter.plugin.common.MethodCallHandler { *; }
-keep class * extends io.flutter.plugin.common.EventChannel$StreamHandler { *; }

# Google Play Core - Dynamic Delivery (from missing_rules.txt)
-dontwarn com.google.android.play.core.splitcompat.SplitCompatApplication
-dontwarn com.google.android.play.core.splitinstall.SplitInstallException
-dontwarn com.google.android.play.core.splitinstall.SplitInstallManager
-dontwarn com.google.android.play.core.splitinstall.SplitInstallManagerFactory
-dontwarn com.google.android.play.core.splitinstall.SplitInstallRequest$Builder
-dontwarn com.google.android.play.core.splitinstall.SplitInstallRequest
-dontwarn com.google.android.play.core.splitinstall.SplitInstallSessionState
-dontwarn com.google.android.play.core.splitinstall.SplitInstallStateUpdatedListener
-dontwarn com.google.android.play.core.tasks.OnFailureListener
-dontwarn com.google.android.play.core.tasks.OnSuccessListener
-dontwarn com.google.android.play.core.tasks.Task

# Additional Flutter plugin rules
-keep class com.google.navigation.** { *; }
-keep class com.google.android.libraries.navigation.** { *; }
-dontwarn com.google.navigation.**
-dontwarn com.google.android.libraries.navigation.**

# WebSocket Channel
-keep class io.flutter.plugins.webviewflutter.** { *; }
-dontwarn io.flutter.plugins.webviewflutter.**

# Connectivity Plus
-keep class com.baseflow.connectivity_plus.** { *; }
-dontwarn com.baseflow.connectivity_plus.**

# Package Info Plus
-keep class dev.fluttercommunity.plus.packageinfo.** { *; }
-dontwarn dev.fluttercommunity.plus.packageinfo.**

# Google Navigation Flutter Plugin
-keep class com.google.android.libraries.navigation.** { *; }
-keep interface com.google.android.libraries.navigation.** { *; }
-dontwarn com.google.android.libraries.navigation.**

# Flutter Polyline Points
-keep class com.google.maps.android.** { *; }
-dontwarn com.google.maps.android.**

# Auto Route
-keep class **$**RouteInformation { *; }
-keep class **Route { *; }
-keepclasseswithmembers class * {
    @* <fields>;
}

# Freezed and JSON Serialization
-keep class **$_** { *; }
-keep @interface kotlin.Metadata { *; }
-keep class kotlin.Metadata { *; }

# Injectable/GetIt
-keep class **_** { *; }
-keep class * extends **Module { *; }

# General reflection for plugins
-keepattributes Signature
-keepattributes *Annotation*
-keepattributes EnclosingMethod
-keepattributes InnerClasses