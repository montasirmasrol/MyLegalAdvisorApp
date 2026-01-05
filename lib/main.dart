import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:my_legal_advisor/services/auth_service.dart';
import 'package:my_legal_advisor/services/notification_service.dart';
import 'package:my_legal_advisor/screens/splash_screen.dart';
import 'package:my_legal_advisor/utils/app_theme.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  if (kIsWeb) {
    // For web, Firebase is initialized via the script in index.html
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: 'AIzaSyBedNt-jiAf_0-WnP7k_nr0vYQWLE31kcQ',
        authDomain: 'mylegaladvisor-dec71.firebaseapp.com',
        projectId: 'mylegaladvisor-dec71',
        storageBucket: 'mylegaladvisor-dec71.firebasestorage.app',
        messagingSenderId: '738493226144',
        appId: '1:738493226144:web:3e568df467d65ce4f97dc5',
      ),
    );
  } else {
    // For mobile platforms
    await Firebase.initializeApp();
  }
  
  // Initialize notifications (only for non-web platforms)
  if (!kIsWeb) {
    await NotificationService.initialize();
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
      ],
      child: MaterialApp(
        title: 'MyLegalAdvisor',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}

