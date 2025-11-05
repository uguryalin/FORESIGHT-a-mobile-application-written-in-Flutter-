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
      case TargetPlatform.windows:
        return windows;

      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDk7utyT1_LM_314UiqH6v3lzqBcXdpJFI',
    appId: '1:470245909781:web:53b404265161d61c90f51c',
    messagingSenderId: '470245909781',
    projectId: 'foresight-app-dc209',
    authDomain: 'foresight-app-dc209.firebaseapp.com',
    storageBucket: 'foresight-app-dc209.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyBxCwvX5buMsYq_fvbKTHH4jpVhIkKsSaU',
    appId: '1:470245909781:android:9d4a45164bec92f190f51c',
    messagingSenderId: '470245909781',
    projectId: 'foresight-app-dc209',
    storageBucket: 'foresight-app-dc209.firebasestorage.app',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDk7utyT1_LM_314UiqH6v3lzqBcXdpJFI',
    appId: '1:470245909781:web:0ff6b263eafb67c890f51c',
    messagingSenderId: '470245909781',
    projectId: 'foresight-app-dc209',
    authDomain: 'foresight-app-dc209.firebaseapp.com',
    storageBucket: 'foresight-app-dc209.firebasestorage.app',
  );
}
