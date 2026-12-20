# Android build issues — knowledge base

Maintained by `android-compiler-agent`. Each entry is a genuinely new, resolved native/Gradle
build failure — symptom, root cause, fix. Not a per-run log; don't add an entry for something
that wasn't actually fixed, and don't duplicate an existing entry.

<!-- android-compiler-agent: append new entries below this line -->

## `cannot access GeneratedAndroidFirebaseAuth` after an interrupted/concurrent build

- **Symptom:** `GeneratedPluginRegistrant.java: error: cannot access GeneratedAndroidFirebaseAuth ... class file ... not found` (`:app:compileDebugJavaWithJavac`); an earlier run may show `Unable to delete directory .../build/firebase_auth/intermediates/javac/debug/compileDebugJavaWithJavac/classes`.
- **Root cause:** a build was interrupted or ran concurrently in the same checkout, leaving half-written javac intermediates for the plugin under `build/firebase_auth`.
- **Fix:** with no build running, `cd android && ./gradlew --stop`, then `rm -rf build/firebase_auth` (regenerates), then rebuild.
