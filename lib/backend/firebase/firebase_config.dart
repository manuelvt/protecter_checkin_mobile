import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

Future initFirebase() async {
  if (kIsWeb) {
    await Firebase.initializeApp(
        options: FirebaseOptions(
            apiKey: "AIzaSyAvSg4ELHxwxIb-hHqUZs03XNmiSfjsDjg",
            authDomain: "brave-anagram-245723.firebaseapp.com",
            projectId: "brave-anagram-245723",
            storageBucket: "brave-anagram-245723.appspot.com",
            messagingSenderId: "871270130946",
            appId: "1:871270130946:web:dc6458dbf6c9d06a288e1b",
            measurementId: "G-6WBC36YRTS"));
  } else {
    await Firebase.initializeApp();
  }
}
