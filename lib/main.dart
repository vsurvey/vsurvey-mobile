import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'constants/colors.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/main_navigation_screen.dart';
import 'screens/profile_completion_screen.dart';
import 'utils/auth_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    if (e.toString().contains('duplicate-app')) {
      // Firebase already initialized, continue
    } else {
      rethrow;
    }
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'V Survey',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: AppColors.white,
        fontFamily: 'Rubik', // Set Rubik as the default font
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontFamily: 'PlayfairDisplay', color: AppColors.textDark),
          displayMedium: TextStyle(fontFamily: 'PlayfairDisplay', color: AppColors.textDark),
          displaySmall: TextStyle(fontFamily: 'PlayfairDisplay', color: AppColors.textDark),
          headlineLarge: TextStyle(fontFamily: 'PlayfairDisplay', color: AppColors.textDark),
          headlineMedium: TextStyle(fontFamily: 'PlayfairDisplay', color: AppColors.textDark),
          headlineSmall: TextStyle(fontFamily: 'PlayfairDisplay', color: AppColors.textDark),
          titleLarge: TextStyle(fontFamily: 'Rubik', color: AppColors.textDark, fontWeight: FontWeight.bold),
          bodyLarge: TextStyle(fontFamily: 'Rubik', color: AppColors.textDark),
          bodyMedium: TextStyle(fontFamily: 'Rubik', color: AppColors.textLight),
        ),
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const AuthWrapper(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        if (snapshot.hasData) {
          return const ProfileCheckWrapper();
        }
        
        return const LoginScreen();
      },
    );
  }
}

class ProfileCheckWrapper extends StatelessWidget {
  const ProfileCheckWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: AuthService.isProfileComplete(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        if (snapshot.data == true) {
          return const MainNavigationScreen();
        }
        
        return const ProfileCompletionScreen();
      },
    );
  }
}