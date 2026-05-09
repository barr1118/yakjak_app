import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

import 'core/globals.dart';
import 'services/auth_service.dart';
import 'services/firestore_service.dart';
import 'screens/main_layout.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    authService = AuthService();
    firestoreService = FirestoreService();
  } catch (e) {
    debugPrint('Firebase init error: $e');
  }
  runApp(YakJakApp());
}

class YakJakApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: appLanguage,
      builder: (context, lang, child) {
        return MaterialApp(
          title: 'YakJak',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF1a1203), // Background
            primaryColor: const Color(0xFFbbcca3), // Primary Sage
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFbbcca3),
              onPrimary: Color(0xFF273417),
              surface: Color(0xFF271e0c), // Surface Container
              onSurface: Color(0xFFf1e1c3),
              secondary: Color(0xFFea580c), // Orange accent
            ),
            textTheme: GoogleFonts.lexendTextTheme(
              Theme.of(context).textTheme.apply(
                bodyColor: const Color(0xFFf1e1c3),
                displayColor: const Color(0xFFf1e1c3),
              ),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF140d01), // Surface Container Lowest
              foregroundColor: Color(0xFFf1e1c3),
              elevation: 0,
            ),
          ),
          home: MainLayout(),
        );
      },
    );
  }
}
 