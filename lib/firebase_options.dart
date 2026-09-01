// File generated for gearnest-app Firebase project.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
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
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyBcIEEGK-KL4Xaui-_j0VeQ1rCcICCeIRg',
    appId: '1:10924657126:web:c66f88aa2e5b563e146e27',
    messagingSenderId: '10924657126',
    projectId: 'gearnest-app',
    authDomain: 'gearnest-app.firebaseapp.com',
    databaseURL: 'https://gearnest-app-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'gearnest-app.firebasestorage.app',
    measurementId: 'G-P84ZDVQXV1',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAz8OlNy96__PbZcO18bsyEcFUHJCjhA_Y',
    appId: '1:10924657126:android:240e0398e3e69c8a146e27',
    messagingSenderId: '10924657126',
    projectId: 'gearnest-app',
    databaseURL: 'https://gearnest-app-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'gearnest-app.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBcIEEGK-KL4Xaui-_j0VeQ1rCcICCeIRg',
    appId: '1:10924657126:web:c66f88aa2e5b563e146e27',
    messagingSenderId: '10924657126',
    projectId: 'gearnest-app',
    databaseURL: 'https://gearnest-app-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'gearnest-app.firebasestorage.app',
    iosBundleId: 'com.example.gearnest',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBcIEEGK-KL4Xaui-_j0VeQ1rCcICCeIRg',
    appId: '1:10924657126:web:c66f88aa2e5b563e146e27',
    messagingSenderId: '10924657126',
    projectId: 'gearnest-app',
    databaseURL: 'https://gearnest-app-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'gearnest-app.firebasestorage.app',
    iosBundleId: 'com.example.gearnest',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyBcIEEGK-KL4Xaui-_j0VeQ1rCcICCeIRg',
    appId: '1:10924657126:web:c66f88aa2e5b563e146e27',
    messagingSenderId: '10924657126',
    projectId: 'gearnest-app',
    authDomain: 'gearnest-app.firebaseapp.com',
    databaseURL: 'https://gearnest-app-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'gearnest-app.firebasestorage.app',
    measurementId: 'G-P84ZDVQXV1',
  );
}
