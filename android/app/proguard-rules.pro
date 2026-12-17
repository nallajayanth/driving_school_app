# Preserve Flutter embedding and plugin registration
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Fix AGP 9.x R8 Full Mode stripping RoomDatabase / WorkDatabase_Impl reflection constructors
-keep class * extends androidx.room.RoomDatabase {
    public <init>();
    <init>(...);
    *;
}
-keep class androidx.work.impl.WorkDatabase_Impl {
    public <init>();
    *;
}
-keep class * extends androidx.startup.Initializer {
    public <init>();
    *;
}
-keep class * extends androidx.work.ListenableWorker {
    public <init>(android.content.Context, androidx.work.WorkerParameters);
}
-keep class androidx.work.impl.workers.** { *; }

# Keep Google Mobile Ads & EU UMP Consent SDK classes
-keep class com.google.android.gms.ads.** { *; }
-keep class com.google.android.ump.** { *; }
-dontwarn com.google.android.gms.ads.**
-dontwarn androidx.work.**
-dontwarn com.google.android.play.core.**
