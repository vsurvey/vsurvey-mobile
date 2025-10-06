import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'constants/colors.dart';
import 'firebase_options.dart';
import 'screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Survey App',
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
      home: const LoginScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}