import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Firebase configuration for Fellow4U project.
/// Replace placeholder values with your actual Firebase project config
/// from https://console.firebase.google.com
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
      default:
        throw UnsupportedError('Nền tảng chưa được hỗ trợ');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBmeD_B_EQ77IMWR6t8PGdQoEJan-Z6IfM',
    appId: '1:990427733285:web:ce8bdea7cb709e1fb6cecc',
    messagingSenderId: '990427733285',
    projectId: 'fellow4u-new-3f1d4',
    authDomain: 'fellow4u-new-3f1d4.firebaseapp.com',
    storageBucket: 'fellow4u-new-3f1d4.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCcBWJ6e-tKUPs0G-AgU3lsiLYZ3nSsIlE',
    appId: '1:196754231939:android:3ffa6616799e24cd2081b6',
    messagingSenderId: '196754231939',
    projectId: 'fellow4u-app-ff8ea',
    storageBucket: 'fellow4u-app-ff8ea.firebasestorage.app',
  );

  // TODO: Replace with your actual Firebase iOS config
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDEMPLE-REPLACE-THIS',
    appId: '1:000000000000:ios:aaaaaaaaaaaaaaaa',
    messagingSenderId: '000000000000',
    projectId: 'fellow4u-project',
    storageBucket: 'fellow4u-project.appspot.com',
    iosBundleId: 'com.example.fellow4u',
  );
}
