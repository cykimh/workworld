// 이 파일은 `flutterfire configure`로 생성되며, 손으로 수정하지 않는다.
// 프로젝트: workworld-41a33

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions는 이 플랫폼을 지원하지 않습니다. '
          'flutterfire configure를 실행해주세요.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDXE8sz5bFhYJ0vlZunmuV4tLltkBFlA0o',
    appId: '1:530675027169:web:5d45f31ece4f7752f43ba0',
    messagingSenderId: '530675027169',
    projectId: 'workworld-41a33',
    authDomain: 'workworld-41a33.firebaseapp.com',
    storageBucket: 'workworld-41a33.firebasestorage.app',
    measurementId: 'G-B867XEJ9XC',
  );

  // TODO: flutterfire configure 실행 후 아래 값들이 자동으로 채워집니다.

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB2pHMmSHNYyW6KGmsCZpTfq3hqm3sd3ts',
    appId: '1:530675027169:android:24771474a2035ca3f43ba0',
    messagingSenderId: '530675027169',
    projectId: 'workworld-41a33',
    storageBucket: 'workworld-41a33.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCALg6wbG9R6epmjrP4NKWWpz_qvPaod5I',
    appId: '1:530675027169:ios:30291d21a9668a6cf43ba0',
    messagingSenderId: '530675027169',
    projectId: 'workworld-41a33',
    storageBucket: 'workworld-41a33.firebasestorage.app',
    iosBundleId: 'com.workworld.app',
  );

}