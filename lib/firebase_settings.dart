import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Public Firebase client identifiers for the Android and Web apps.
class FirebaseSettings {
  static const _projectId = 'dart-flutter-lab-rodion';
  static const _senderId = '882942332718';

  static const _webApiKey = 'AIzaSyB_qwaRvL_I986X5aukBEMTdX5klVTdMms';
  static const _webAppId = '1:882942332718:web:f17c42751a8726f4da34bf';
  static const _androidApiKey = 'AIzaSyAfK13DkFMw4BDfsrGDFL6H02wjKfbjy-k';
  static const _androidAppId = '1:882942332718:android:654dd34c063ab3c4da34bf';

  static String get apiKey => kIsWeb ? _webApiKey : _androidApiKey;
  static String get appId => kIsWeb ? _webAppId : _androidAppId;
  static const messagingSenderId = _senderId;
  static const projectId = _projectId;
  static const authDomain = 'dart-flutter-lab-rodion.firebaseapp.com';

  static bool get isConfigured =>
      apiKey.isNotEmpty &&
      appId.isNotEmpty &&
      messagingSenderId.isNotEmpty &&
      projectId.isNotEmpty;

  static FirebaseOptions get options => FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    messagingSenderId: messagingSenderId,
    projectId: projectId,
    authDomain: kIsWeb ? authDomain : null,
  );
}
