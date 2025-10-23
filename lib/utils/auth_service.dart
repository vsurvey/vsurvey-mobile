import '../services/firebase_service.dart';
import '../models/admin_models.dart' as models;
import '../app_config.dart';
import 'user_service.dart';

class AuthService {
  static String get clientId => AppConfig.clientId;

  static Future<bool> signInWithEmail(String email, String password) async {
    try {
      print('AuthService: Starting login process for: $email');
      
      // Step 1: Check user role and status BEFORE authentication
      print('AuthService: Checking user role and status before authentication...');
      final userCheck = await FirebaseService.checkUserBeforeAuth(email);
      
      if (!userCheck['exists']) {
        print('AuthService: User does not exist in database');
        throw Exception(userCheck['message']);
      }
      
      if (!userCheck['valid']) {
        print('AuthService: User validation failed: ${userCheck['message']}');
        throw Exception(userCheck['message']);
      }
      
      // Step 2: Proceed with Firebase authentication only if user is valid
      print('AuthService: User validation passed, proceeding with Firebase authentication...');
      final user = await FirebaseService.signInWithEmail(email, password);
      
      if (user != null) {
        print('AuthService: Firebase authentication successful, fetching user data...');
        final userData = await FirebaseService.getUserData(user.email!);
        if (userData != null) {
          print('AuthService: User data found, saving to local storage...');
          await UserService.saveUserData(userData);
          print('AuthService: Login successful');
          return true;
        } else {
          print('AuthService: User data not found in database');
          throw Exception('User data not found in the database.');
        }
      }
      
      print('AuthService: Firebase authentication returned null user');
      return false;
    } catch (e) {
      print('AuthService: Login failed with error: ${e.toString()}');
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