import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'notifications/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await NotificationService.initialize();
  await NotificationService.startListening();

  if (Platform.isAndroid) {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'AIzaSyCp7rneXYfScfcOW5_m1UOD53YJ6plkLVk',
        appId: '1:190732813575:android:f6e3ced4e247a4c858b1a2',
        messagingSenderId: '190732813575',
        projectId: 'medicare-3eac9',
      ),
    );
  } else {
    await Firebase.initializeApp();
  }

  runApp(const MedicareApp());
}
