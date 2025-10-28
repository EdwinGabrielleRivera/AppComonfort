import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:presidencia/firebase_options.dart';
import 'package:presidencia/utils/constants.dart';
import 'package:presidencia/screens/login_page.dart';
import 'package:presidencia/screens/profile_check_page.dart';
import 'package:presidencia/screens/home_page.dart';
import 'package:presidencia/screens/video_capture_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    runApp(const MyApp());
  } catch (e) {
    debugPrint('Error al inicializar Firebase: $e');
    runApp(ErrorApp(errorMessage: e.toString()));
  }
}

class ErrorApp extends StatelessWidget {
  final String errorMessage;
  const ErrorApp({super.key, required this.errorMessage});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Text(
              'Error: No se pudo conectar a Firebase.\n\nDetalle del error:\n$errorMessage',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red, fontSize: 16),
            ),
          ),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Login y Dashboard',
      theme: ThemeData(
        primaryColor: kPrimaryColor,
        colorScheme: ColorScheme.fromSwatch(
          primarySwatch: const MaterialColor(0xFFC8A165, <int, Color>{
            50: Color(0xFFFFF8E1),
            100: Color(0xFFFFECB3),
            200: Color(0xFFFFE082),
            300: Color(0xFFFFD54F),
            400: Color(0xFFFFCA28),
            500: kPrimaryColor,
            600: Color(0xFFB9945B),
            700: Color(0xFFA5854C),
            800: Color(0xFF91773D),
            900: Color(0xFF7C672E),
          }),
        ).copyWith(secondary: kSecondaryColor),
        visualDensity: VisualDensity.adaptivePlatformDensity,
        textTheme: const TextTheme(
          titleLarge: TextStyle(
            color: kWhite,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
          bodyLarge: TextStyle(color: kLightText),
        ),
      ),
      // Aquí están las rutas que habilitan la navegación por nombres.
      routes: {
        '/home': (context) => const HomePage(),
        '/video_capture': (context) => const VideoCapturePage(),
      },
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasData) {
            // El usuario ya está autenticado, verifica si su perfil está completo.
            return const ProfileCheckPage();
          }
          // Si no hay usuario, muestra la página de login.
          return const LoginPage();
        },
      ),
    );
  }
}
