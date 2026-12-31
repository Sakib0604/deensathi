import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';

/// Lets Firebase tell this app from scripts and copies of it. Call it before
/// the first use of Firestore or sign-in.
///
/// Android release builds prove themselves through Google Play; debug builds
/// print a token to register in the Firebase console (docs/release.md).
///
/// Not on the web yet: it needs a reCAPTCHA key and loads Google's script for
/// the visitor. Until it does, App Check must not be enforced for Firestore,
/// or the web app and the admin panel stop working.
Future<void> startAppCheck() async {
  if (kIsWeb) return;
  try {
    await FirebaseAppCheck.instance.activate(
      providerAndroid: kReleaseMode
          ? const AndroidPlayIntegrityProvider()
          : const AndroidDebugProvider(),
      providerApple: kReleaseMode
          ? const AppleDeviceCheckProvider()
          : const AppleDebugProvider(),
    );
  } on Object catch (e) {
    // The app works offline; a missing check only matters online.
    debugPrint('App Check did not start: ${e.runtimeType}');
  }
}
