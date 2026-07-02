import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError('iOS not configured yet.');
      default:
        throw UnsupportedError(
            'Unsupported platform: $defaultTargetPlatform');
    }
  }

  // ── Web ──
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyAOmB6jdz-ASxrZhtkLE4dtAd-dTJo9kuc',
    authDomain: 'fpbs-4ad1e.firebaseapp.com',
    projectId: 'fpbs-4ad1e',
    storageBucket: 'fpbs-4ad1e.firebasestorage.app',
    messagingSenderId: '243159181425',
    appId: '1:243159181425:web:49fb8e8930c6958f60d3d0',
    measurementId: 'G-3WDKXM8ENN',
  );

  // ── Android ──
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBwCQKdusz83gBEfqPK0bHRniOisbh38V8',
    appId: '1:243159181425:android:7b26cacb00d4b0d960d3d0',
    messagingSenderId: '243159181425',
    projectId: 'fpbs-4ad1e',
    storageBucket: 'fpbs-4ad1e.firebasestorage.app',
  );
}