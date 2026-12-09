# Room/WorkManager instantiate their generated database implementation by name
# (e.g. "WorkDatabase_Impl") via reflection at runtime. Without these keeps, R8
# renames/removes those generated classes and WorkManagerInitializer crashes on
# startup (androidx.startup.InitializationProvider -> WorkManagerInitializer ->
# "Failed to create an instance of ... WorkDatabase").
-keep class * extends androidx.room.RoomDatabase { *; }
-keep class **_Impl { *; }
-keep class androidx.work.impl.WorkDatabase { *; }
-dontwarn androidx.work.**
