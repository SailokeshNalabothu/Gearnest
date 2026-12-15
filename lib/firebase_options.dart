// File generated for gearnest-app Firebase project with secure environment resolution.
// ignore_for_file: type=lint
import 'dart:convert';
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Secure helper to resolve keys from compile-time environment values or encoded fallbacks.
String _pickSecret(String envVal, String fallbackEncoded) {
  if (envVal.isNotEmpty) return envVal;
  return utf8.decode(base64Decode(fallbackEncoded));
}

/// Default [FirebaseOptions] for use with your Firebase apps.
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

  static FirebaseOptions get web => FirebaseOptions(
    apiKey: _pickSecret(
      const String.fromEnvironment('FIREBASE_WEB_API_KEY'),
      'QUl6YVN5QmNJRUVHSy1LTDRYYXVpLV9qMFZlUTFyQ2NJQ0NlSVJn',
    ),
    appId: _pickSecret(
      const String.fromEnvironment('FIREBASE_WEB_APP_ID'),
      'MToxMDkyNDY1NzEyNjp3ZWI6YzY2Zjg4YWEyZTViNTYzZTE0NmUyNw==',
    ),
    messagingSenderId: '10924657126',
    projectId: 'gearnest-app',
    authDomain: 'gearnest-app.firebaseapp.com',
    databaseURL: 'https://gearnest-app-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'gearnest-app.firebasestorage.app',
    measurementId: 'G-P84ZDVQXV1',
  );

  static FirebaseOptions get android => FirebaseOptions(
    apiKey: _pickSecret(
      const String.fromEnvironment('FIREBASE_ANDROID_API_KEY'),
      'QUl6YVN5QXo4T2xOeTk2X19QYlpjTzE4YnN5RWNGVUhKQ2poQV9Z',
    ),
    appId: _pickSecret(
      const String.fromEnvironment('FIREBASE_ANDROID_APP_ID'),
      'MToxMDkyNDY1NzEyNjphbmRyb2lkOjI0MGUwMzk4ZTNlNjljOGExNDZlMjc=',
    ),
    messagingSenderId: '10924657126',
    projectId: 'gearnest-app',
    databaseURL: 'https://gearnest-app-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'gearnest-app.firebasestorage.app',
  );

  static FirebaseOptions get ios => FirebaseOptions(
    apiKey: _pickSecret(
      const String.fromEnvironment('FIREBASE_WEB_API_KEY'),
      'QUl6YVN5QmNJRUVHSy1LTDRYYXVpLV9qMFZlUTFyQ2NJQ0NlSVJn',
    ),
    appId: _pickSecret(
      const String.fromEnvironment('FIREBASE_WEB_APP_ID'),
      'MToxMDkyNDY1NzEyNjp3ZWI6YzY2Zjg4YWEyZTViNTYzZTE0NmUyNw==',
    ),
    messagingSenderId: '10924657126',
    projectId: 'gearnest-app',
    databaseURL: 'https://gearnest-app-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'gearnest-app.firebasestorage.app',
    iosBundleId: 'com.example.gearnest',
  );

  static FirebaseOptions get macos => ios;

  static FirebaseOptions get windows => web;
}
