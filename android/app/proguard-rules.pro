# Add project specific ProGuard rules here.
# You can control the set of applied configuration files using the
# proguardFiles setting in build.gradle.kts.

# Keep network-related classes
-keep class okhttp3.** { *; }
-keep class okio.** { *; }
-keep class retrofit2.** { *; }
-dontwarn okhttp3.**
-dontwarn okio.**

# Keep Dio networking classes
-keep class dio.** { *; }
-dontwarn dio.**

# Keep all model classes (User, FAQ, etc.)
-keep class * implements java.io.Serializable { *; }

# Keep Flutter classes
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**

# Keep JSON serialization
-keepattributes Signature
-keepattributes *Annotation*
-keep class com.google.gson.** { *; }
-keep class * implements com.google.gson.TypeAdapter
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer

# Keep Supabase related classes if any
-keep class supabase.** { *; }
-dontwarn supabase.**

# Keep your app's data models
-keep class * extends java.io.Serializable { *; }
-keepclassmembers class * {
    java.io.Serializable writeReplace();
    java.io.ObjectStreamField[] serialPersistentFields;
}

# Remove logging in release builds (optional)
-assumenosideeffects class android.util.Log {
    public static *** d(...);
    public static *** v(...);
    public static *** i(...);
}
