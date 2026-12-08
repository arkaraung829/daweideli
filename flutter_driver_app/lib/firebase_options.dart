import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform =>
      defaultTargetPlatform == TargetPlatform.iOS ? ios : android;
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDzvVLOPcLM4gGijNGwvuX2FhKVlrTvQMY', appId: '1:1052941313699:android:ae0d5a99a56d08d0618116',
    messagingSenderId: '1052941313699', projectId: 'daweideli', storageBucket: 'daweideli.firebasestorage.app');
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAUy7wjv-VVNd1rQXDIDNVor-9FkyrSfyU', appId: '1:1052941313699:ios:cb4309d7c7dd569a618116', messagingSenderId: '1052941313699',
    projectId: 'daweideli', storageBucket: 'daweideli.firebasestorage.app', iosBundleId: 'com.daweideli.driver');
}
