import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'infrastructure/local_storage/local_storage.dart';
import 'package:flutter_gemini/flutter_gemini.dart';
import 'package:quick/presentation/app_widget.dart';
import 'package:firebase_core/firebase_core.dart';
import 'domain/di/dependency_manager.dart';
import 'package:quick/app_constants.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  await Firebase.initializeApp();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  // SystemChrome.setPreferredOrientations(
  //     [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  await LocalStorage.init();
  Gemini.init(apiKey: AppConstants.geminiKey);
  setUpDependencies();
  runApp(const AppWidget());
}

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}
