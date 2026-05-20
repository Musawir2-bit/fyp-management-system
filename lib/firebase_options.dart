// File generated from your existing Firebase project configuration.
// Project: fypmanagementsystem-130b8 (do not run flutterfire configure over this).

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for your Firebase project.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return ios;
      case TargetPlatform.windows:
        return windows;
      default:
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB67Bl_Td5RI949-WDEA0hVqx3b-FUIHvw',
    appId: '1:280443016478:android:059390d9ee2e722604650f',
    messagingSenderId: '280443016478',
    projectId: 'fypmanagementsystem-130b8',
    storageBucket: 'fypmanagementsystem-130b8.firebasestorage.app',
  );

  /// Add a Web app in Firebase Console and replace appId if web login fails.
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyB67Bl_Td5RI949-WDEA0hVqx3b-FUIHvw',
    appId: '1:280443016478:android:059390d9ee2e722604650f',
    messagingSenderId: '280443016478',
    projectId: 'fypmanagementsystem-130b8',
    authDomain: 'fypmanagementsystem-130b8.firebaseapp.com',
    storageBucket: 'fypmanagementsystem-130b8.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyB67Bl_Td5RI949-WDEA0hVqx3b-FUIHvw',
    appId: '1:280443016478:android:059390d9ee2e722604650f',
    messagingSenderId: '280443016478',
    projectId: 'fypmanagementsystem-130b8',
    storageBucket: 'fypmanagementsystem-130b8.firebasestorage.app',
    iosBundleId: 'com.musawir',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyB67Bl_Td5RI949-WDEA0hVqx3b-FUIHvw',
    appId: '1:280443016478:android:059390d9ee2e722604650f',
    messagingSenderId: '280443016478',
    projectId: 'fypmanagementsystem-130b8',
    storageBucket: 'fypmanagementsystem-130b8.firebasestorage.app',
  );
}
