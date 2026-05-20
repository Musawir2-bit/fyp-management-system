# How to run FYP Management System

## Problems that were fixed

1. **`google-services.json` was misnamed** (`google-services (6).json`) — Gradle could not read Firebase config.
2. **Package mismatch** — Firebase uses `com.musawir`; app was `com.example.fyp_management_system`. Android `applicationId` now matches Firebase.
3. **Missing `firebase_options.dart`** — Added from your existing Firebase project `fypmanagementsystem-130b8`.
4. **Chrome / Web out of memory** — Web compile needs a lot of RAM. Prefer **Android phone** or **Windows desktop**.

## Recommended: run on Android phone

1. Enable **Developer options** and **USB debugging** on your phone.
2. Connect USB, then:

```powershell
cd "C:\Users\hp\Documents\MAD FYP PROJECT\fyp_management_system"
flutter pub get
flutter devices
flutter run
```

Choose your **phone** (not Chrome).

## Or run on Windows desktop

```powershell
flutter run -d windows
```

## Avoid Chrome if you see "Out of memory"

Web build failed with:

```
error: Out of memory.
The Dart compiler exited unexpectedly.
```

Close other apps and use Android or Windows instead.

## If Gradle fails

```powershell
cd android
.\gradlew --stop
cd ..
flutter clean
flutter pub get
flutter run
```

## Firebase Console checklist

- **Authentication** → Email/Password enabled
- **Firestore** → Database created
- **Storage** → Enabled
- Deploy rules: `firebase deploy --only firestore:rules,storage`
