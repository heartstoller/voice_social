import 'package:firebase_core/firebase_core.dart' show Firebase;

class FirebaseConfig {
  static Future<void> initialize() async {
    await Firebase.initializeApp();
  }
}
