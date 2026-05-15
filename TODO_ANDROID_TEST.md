# TODO: Enable Android Testing with Android Studio

## Plan Steps (Approved: Use Android Studio):
- [x] Step 1: Install/Update Android Studio (includes cmdline-tools)
- [x] Step 2: Open this Flutter project in Android Studio (File > Open > select CWD)
- [ ] Step 3: In Android Studio: SDK Manager > Install missing cmdline-tools, accept licenses
- [ ] Step 4: Tools > AVD Manager > Create/start Android emulator (e.g., Pixel API 34)
- [ ] Step 5: flutter clean & flutter pub get
- [ ] Step 6: Run app: Android Studio 'Run' button or `flutter run` (select emulator)
- [ ] Step 7: Handle runtime issues (Firebase/Maps config if errors)
- [ ] Step 8: Test app functionality on Android
- [ ] Step 9: Update this TODO with completion
- [ ] Step 10: attempt_completion

**Current Status:** Plan approved. Flutter doctor shows Android SDK present but missing cmdline-tools. Compile errors fixed.

**Commands to run later:**
```
flutter clean
flutter pub get
flutter doctor
flutter run
```

**Notes:**
- Download Android Studio: https://developer.android.com/studio
- After install, set ANDROID_HOME if needed (usually auto).
- Firebase/Maps may need config later (google-services.json, API keys).
