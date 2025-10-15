import 'package:shared_preferences/shared_preferences.dart';
import '../models/admin_models.dart' as models;

class UserService {
  static const String _userIdKey = 'user_id';
  static const String _nameKey = 'name';
  static const String _emailKey = 'email';
  static const String _phoneKey = 'phone';
  // NEW: Keys for storing client and superadmin IDs
  static const String _clientIdKey = 'client_id';
  static const String _superadminIdKey = 'superadmin_id';
  // NEW: Key for storing the local profile photo
  static const String _profilePhotoKey = 'profile_photo_base64';

  static Future<void> saveUserData(models.User user, {String? clientId, String? superadminId}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userIdKey, user.id);
    await prefs.setString(_nameKey, user.name);
    await prefs.setString(_emailKey, user.email);
    await prefs.setString(_phoneKey, user.phone ?? '');
    // NEW: Save client and superadmin IDs
    if (clientId != null) {
      await prefs.setString(_clientIdKey, clientId);
    }
    if (superadminId != null) {
      await prefs.setString(_superadminIdKey, superadminId);
    }
    // Don't overwrite a local photo when saving other user data
    if (user.profilePhoto != null && user.profilePhoto!.isNotEmpty) {
      await prefs.setString(_profilePhotoKey, ''); // Clear local if network one exists
    }
  }

  // NEW: Method to save the base64 photo string
  static Future<void> saveProfilePhoto(String base64String) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profilePhotoKey, base64String);
  }

  // NEW: Method to get the base64 photo string
  static Future<String?> getProfilePhoto() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_profilePhotoKey);
  }

  static Future<Map<String, String?>> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'id': prefs.getString(_userIdKey),
      'name': prefs.getString(_nameKey),
      'email': prefs.getString(_emailKey),
      'phone': prefs.getString(_phoneKey),
      // NEW: Retrieve client and superadmin IDs
      'client_id': prefs.getString(_clientIdKey),
      'superadmin_id': prefs.getString(_superadminIdKey),
    };
  }

  static Future<String?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_userIdKey);
  }

  static Future<String> getUserName() async {
    final userData = await getUserData();
    return userData['name'] ?? 'User';
  }

  static Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userIdKey);
    await prefs.remove(_nameKey);
    await prefs.remove(_emailKey);
    await prefs.remove(_phoneKey);
    // NEW: Clear client and superadmin IDs on logout
    await prefs.remove(_clientIdKey);
    await prefs.remove(_superadminIdKey);
    await prefs.remove(_profilePhotoKey); // Clear photo on logout
  }
}