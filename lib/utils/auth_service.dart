import 'package:http/http.dart' as http;
import 'dart:convert';

class AuthService {
  static String? _currentUserEmail;
  static const String _apiUrl = 'https://survey.free.beeceptor.com/GetUser';

  static Future<bool> signInWithEmail(String email) async {
    // Accept any email with @ symbol
    if (email.contains('@')) {
      _currentUserEmail = email;
      return true;
    }
    return false;
  }
  
  static bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  static Future<void> signOut() async {
    _currentUserEmail = null;
  }

  static String? get currentUserEmail => _currentUserEmail;
  
  static bool get isSignedIn => _currentUserEmail != null;
}