import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    return const FirebaseOptions(
      apiKey: 'AIzaSyAgoo3l0P0xkoDBhC4rvft9Tf5O9bNN5Yw',
      appId: '1:37520794173:web:a4368f81ff1391ee500054',
      messagingSenderId: '37520794173',
      projectId: 'quickserve-dispatch',
      databaseURL: 'https://quickserve-dispatch-default-rtdb.firebaseio.com',
      storageBucket: 'quickserve-dispatch.firebasestorage.app',
    );
  }
}
