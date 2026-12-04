# R8 / ProGuard rules for BoxWise Native Android
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod

-keep class com.bhrikuty.boxwise.data.** { *; }
-keep class * extends androidx.room.RoomDatabase
-keep @androidx.room.Entity class *
-dontwarn androidx.room.paging.**

# Strip debug/verbose logs in production release builds
-assumenosideeffects class android.util.Log {
    public static boolean isLoggable(java.lang.String, int);
    public static int v(...);
    public static int d(...);
    public static int i(...);
}
