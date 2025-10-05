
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
        // Check if user exists in client's users collection
        final userData = await FirebaseService.getUserData(user.email!, clientId);
        if (userData != null) {
          // User exists, save to local storage
          await UserService.saveUserData(userData);
          return true;
        } else {
          // User not found in this client's database
          throw Exception('User not authorized for this client');
        }
      }
      return false;
    } catch (e) {
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  static Future<bool> isProfileComplete() async {
    final user = FirebaseService.currentUser;
    if (user == null) return false;
    
    final userData = await FirebaseService.getUserData(user.email!, clientId);
    return userData != null && userData.name.isNotEmpty;
  }

  static Future<models.User?> getCurrentUserData() async {
    final user = FirebaseService.currentUser;
    if (user == null) return null;
    
    return await FirebaseService.getUserData(user.email!, clientId);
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