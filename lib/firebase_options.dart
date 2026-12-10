// Firebase configuration for the FRAD Android app.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('FRAD is configured for Android only.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError('FRAD is configured for Android only.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD3-m-HouQtuisEuzzyAj0CujpolyAStwI',
    appId: '1:646237276420:android:d75f141bbe2230c646a851',
    messagingSenderId: '646237276420',
    projectId: 'frad-507df',
    storageBucket: 'frad-507df.firebasestorage.app',
  );
}
