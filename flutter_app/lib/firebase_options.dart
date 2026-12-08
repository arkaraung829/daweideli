// Generated from google-services.json / GoogleService-Info.plist.
// Firebase client keys are not secrets (they identify the project; security is
// enforced by Firebase rules + API key restrictions).
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        return android;
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDzvVLOPcLM4gGijNGwvuX2FhKVlrTvQMY',
    appId: '1:1052941313699:android:8a1563c7affc1400618116',
    messagingSenderId: '1052941313699',
    projectId: 'daweideli',
    storageBucket: 'daweideli.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAUy7wjv-VVNd1rQXDIDNVor-9FkyrSfyU',
    appId: '1:1052941313699:ios:3c4a55c549d265b8618116',
    messagingSenderId: '1052941313699',
    projectId: 'daweideli',
    storageBucket: 'daweideli.firebasestorage.app',
    iosBundleId: 'com.daweideli.app',
  );
}
