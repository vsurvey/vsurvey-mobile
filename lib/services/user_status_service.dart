import 'dart:async';
import 'package:flutter/material.dart';
import 'firebase_service.dart';
import '../utils/auth_service.dart';
import '../screens/login_screen.dart';

class UserStatusService {
  static Timer? _statusCheckTimer;
  static BuildContext? _context;
  
  static void startStatusMonitoring(BuildContext context) {
    _context = context;
    // Check immediately when starting
    _checkUserStatus();
    // Then check every 30 seconds
    _statusCheckTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      _checkUserStatus();
    });
  }
  
  static void stopStatusMonitoring() {
    _statusCheckTimer?.cancel();
    _statusCheckTimer = null;
    _context = null;
  }
  
  static Future<void> _checkUserStatus() async {
    final userEmail = AuthService.currentUserEmail;
    if (userEmail == null || _context == null) return;
    
    final isActive = await FirebaseService.isUserActiveInDB(userEmail);
    if (!isActive) {
      await _performAutoLogout();
    }
  }
  
  static Future<void> _performAutoLogout() async {
    if (_context == null) return;
    
    await FirebaseService.signOut();
    
    Navigator.of(_context!).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
    
    ScaffoldMessenger.of(_context!).showSnackBar(
      const SnackBar(
        content: Text('Your account has been deactivated. Please contact support.'),
        backgroundColor: Colors.red,
      ),
    );
  }
}