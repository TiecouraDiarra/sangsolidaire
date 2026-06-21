// 📁 lib/firebase_options.dart (version manuelle)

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
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        return linux;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'VOTRE_API_KEY_WEB',
    appId: 'VOTRE_APP_ID_WEB',
    messagingSenderId: 'VOTRE_SENDER_ID',
    projectId: 'bloodlink-mali',
    authDomain: 'bloodlink-mali.firebaseapp.com',
    storageBucket: 'bloodlink-mali.appspot.com',
    measurementId: 'VOTRE_MEASUREMENT_ID',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'VOTRE_API_KEY_ANDROID',
    appId: 'VOTRE_APP_ID_ANDROID',
    messagingSenderId: 'VOTRE_SENDER_ID',
    projectId: 'bloodlink-mali',
    storageBucket: 'bloodlink-mali.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'VOTRE_API_KEY_IOS',
    appId: 'VOTRE_APP_ID_IOS',
    messagingSenderId: 'VOTRE_SENDER_ID',
    projectId: 'bloodlink-mali',
    storageBucket: 'bloodlink-mali.appspot.com',
    iosClientId: 'VOTRE_IOS_CLIENT_ID',
    iosBundleId: 'com.example.sangsolidaire',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'VOTRE_API_KEY_MACOS',
    appId: 'VOTRE_APP_ID_MACOS',
    messagingSenderId: 'VOTRE_SENDER_ID',
    projectId: 'bloodlink-mali',
    storageBucket: 'bloodlink-mali.appspot.com',
    iosClientId: 'VOTRE_IOS_CLIENT_ID',
    iosBundleId: 'com.example.sangsolidaire',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'VOTRE_API_KEY_WINDOWS',
    appId: 'VOTRE_APP_ID_WINDOWS',
    messagingSenderId: 'VOTRE_SENDER_ID',
    projectId: 'bloodlink-mali',
    authDomain: 'bloodlink-mali.firebaseapp.com',
    storageBucket: 'bloodlink-mali.appspot.com',
  );

  static const FirebaseOptions linux = FirebaseOptions(
    apiKey: 'VOTRE_API_KEY_LINUX',
    appId: 'VOTRE_APP_ID_LINUX',
    messagingSenderId: 'VOTRE_SENDER_ID',
    projectId: 'bloodlink-mali',
    authDomain: 'bloodlink-mali.firebaseapp.com',
    storageBucket: 'bloodlink-mali.appspot.com',
  );
}