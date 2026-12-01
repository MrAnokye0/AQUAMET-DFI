// File generated for the shared `aquamet-dfi` Firebase project.
// Android values come from android/app/google-services.json,
// iOS values from ios/Runner/GoogleService-Info.plist.
//
// These are client configuration values (public by design), not secrets.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for $defaultTargetPlatform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC7TviH4dmsLnWl1XxB6-munwdzgadrJXU',
    appId: '1:746038435178:android:37a6cd82a5ac0878879913',
    messagingSenderId: '746038435178',
    projectId: 'aquamet-dfi',
    storageBucket: 'aquamet-dfi.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAdzLmC61tXvSxAe9KqbieYDSaKGov00dM',
    appId: '1:746038435178:ios:6df5cf72f9015970879913',
    messagingSenderId: '746038435178',
    projectId: 'aquamet-dfi',
    storageBucket: 'aquamet-dfi.firebasestorage.app',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCdf-_oi4LSdgE2CMctMrLMkCTwDbPA1c4',
    appId: '1:746038435178:web:10bbc490d591c3f5879913',
    messagingSenderId: '746038435178',
    projectId: 'aquamet-dfi',
    authDomain: 'aquamet-dfi.firebaseapp.com',
    storageBucket: 'aquamet-dfi.firebasestorage.app',
    measurementId: 'G-JPQB2MHK3B',
  );
}
