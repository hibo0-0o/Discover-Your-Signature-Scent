import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return const FirebaseOptions(
        apiKey: "AIzaSyCCfD4uUG8SewDEh_hsrHIZcveZVG1ZZSk",
        authDomain: "scentique-6a166.firebaseapp.com",
        projectId: "scentique-6a166",
        storageBucket: "scentique-6a166.firebasestorage.app",
        messagingSenderId: "1078317816138",
        appId: "1:1078317816138:web:e298cb353c12622f7d49b3",
        measurementId: "G-YFTPZEX0TD",
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return const FirebaseOptions(
            apiKey: "AIzaSyCCfD4uUG8SewDEh_hsrHIZcveZVG1ZZSk",
            authDomain: "scentique-6a166.firebaseapp.com",
            projectId: "scentique-6a166",
            storageBucket: "scentique-6a166.firebasestorage.app",
            messagingSenderId: "1078317816138",
            appId: "1:1078317816138:web:9726b1300e92c3037d49b3",
            measurementId: "G-CFV83D0VD9");
      default:
        throw UnsupportedError('Platform not supported');
    }
  }
}
