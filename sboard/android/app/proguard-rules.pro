# ─── Flutter ──────────────────────────────────────────────────────────────────
-keep class io.flutter.** { *; }
-keep class io.flutter.plugin.** { *; }

# ─── Firebase ─────────────────────────────────────────────────────────────────
# Keep Firebase model classes and auto-generated code
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-keepattributes Signature
-keepattributes *Annotation*
-keepattributes EnclosingMethod

# Firestore — keep data model fields for reflection-based serialisation
-keepclassmembers class * {
    @com.google.firebase.firestore.PropertyName <fields>;
}
-keepclassmembers class * {
    public <init>();
}

# Crashlytics
-keepattributes SourceFile,LineNumberTable
-keep public class * extends java.lang.Exception
-keep class com.google.firebase.crashlytics.** { *; }

# ─── Kotlin / Coroutines ──────────────────────────────────────────────────────
-keepclassmembernames class kotlinx.** {
    volatile <fields>;
}
-keep class kotlin.coroutines.** { *; }

# ─── RevenueCat ───────────────────────────────────────────────────────────────
-keep class com.revenuecat.purchases.** { *; }

# ─── Gson / JSON serialisation ────────────────────────────────────────────────
-keepattributes Signature
-keep class sun.misc.Unsafe { *; }
-keep class com.google.gson.** { *; }
-keep class * implements com.google.gson.TypeAdapterFactory
-keep class * implements com.google.gson.JsonSerializer
-keep class * implements com.google.gson.JsonDeserializer

# ─── OkHttp / Retrofit (used by Firebase / Gemini) ───────────────────────────
-dontwarn okhttp3.**
-dontwarn okio.**
-keep class okhttp3.** { *; }
-keep class okio.** { *; }

# ─── CameraX (camera_android_camerax plugin) ──────────────────────────────────
-keep class androidx.camera.** { *; }

# ─── General Android / AndroidX ───────────────────────────────────────────────
-keep class androidx.lifecycle.** { *; }
-keep class androidx.multidex.** { *; }
-dontwarn java.lang.instrument.**
