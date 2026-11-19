# QuickServe — R8/ProGuard keep rules.
# These are referenced by the release build. They become essential once
# code shrinking (isMinifyEnabled = true) is turned on for production.

# ── Razorpay ──────────────────────────────────────────────────────────────
-keep class com.razorpay.** { *; }
-keep class proguard.annotation.** { *; }
-keepattributes *Annotation*
-keepattributes Signature
-dontwarn com.razorpay.**

# Razorpay uses reflection on annotated checkout option fields.
-keepclassmembers class * {
    @proguard.annotation.Keep *;
    @proguard.annotation.KeepClassMembers *;
}

# ── Firebase ──────────────────────────────────────────────────────────────
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

# ── Flutter (defaults are usually enough; kept for safety) ────────────────
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**
