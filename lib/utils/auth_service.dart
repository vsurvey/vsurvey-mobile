import '../services/firebase_service.dart';
import '../models/admin_models.dart' as models;
import '../app_config.dart';
import 'user_service.dart';

class AuthService {
  static String get clientId => AppConfig.clientId;

  static Future<bool> signInWithEmail(String email, String password) async {
    try {
      final user = await FirebaseService.signInWithEmail(email, password);
      if (user != null) {
        // Corrected: getUserData now only takes one argument.
        final userData = await FirebaseService.getUserData(user.email!);
        if (userData != null) {
          // User exists, save to local storage
          await UserService.saveUserData(userData);
          return true;
        } else {
          // User not found in the database
          throw Exception('User data not found in the database.');
        }
      }
      return false;
    } catch (e) {
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  static Future<bool> isProfileComplete() async {
    final user = FirebaseService.currentUser;
    if (user == null || user.email == null) return false;

    return await FirebaseService.isUserProfileComplete(user.email!);
  }

  static Future<models.User?> getCurrentUserData() async {
    final user = FirebaseService.currentUser;
    if (user == null || user.email == null) return null;

    // Corrected: getUserData now only takes one argument.
    return await FirebaseService.getUserData(user.email!);
  }

  static Future<void> signOut() async {
    await FirebaseService.signOut();
    await UserService.clearUserData();
  }

  static Future<void> logout() async {
    await FirebaseService.signOut();
    await UserService.clearUserData();
  }

  static String? get currentUserEmail => FirebaseService.currentUser?.email;
  static String? get currentUserId => FirebaseService.currentUser?.uid;
  static bool get isSignedIn => FirebaseService.currentUser != null;
}