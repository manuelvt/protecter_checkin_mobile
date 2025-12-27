import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

Future initFirebase() async {
  if (kIsWeb) {
    await Firebase.initializeApp(
        options: FirebaseOptions(
            apiKey: "AIzaSyBGdjxUEPqrR5HeQxHfe3hWPGhsOYiJgl0",
            authDomain: "protecter-2.firebaseapp.com",
            projectId: "protecter-2",
            storageBucket: "protecter-2.firebasestorage.app",
            messagingSenderId: "218331867069",
            appId: "1:218331867069:web:f5190f8fccab444a4114d4"));
  } else {
    await Firebase.initializeApp();
  }
}
