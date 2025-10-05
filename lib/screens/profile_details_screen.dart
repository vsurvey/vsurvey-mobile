import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../services/firebase_service.dart'; // Import FirebaseService
import '../utils/auth_service.dart';
import 'login_screen.dart';

class ProfileDetailsScreen extends StatefulWidget {
  const ProfileDetailsScreen({super.key});

  @override
  State<ProfileDetailsScreen> createState() => _ProfileDetailsScreenState();
}

class _ProfileDetailsScreenState extends State<ProfileDetailsScreen> {
  Map<String, dynamic>? userData; // Can be null initially
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // Updated to fetch directly from Firestore
  Future<void> _loadUserData() async {
    final userEmail = AuthService.currentUserEmail;
    if (userEmail != null) {
      final data = await FirebaseService.getFullUserProfile(userEmail);
      setState(() {
        userData = data;
        isLoading = false;
      });
    } else {
      // Handle case where user is not logged in
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _logout(BuildContext context) async {
    await AuthService.signOut();
    if (context.mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    // Handle cases where user data couldn't be loaded
    if (userData == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
        ),
        body: const Center(
          child: Text('Could not load user data.'),
        ),
      );
    }

    // Get full name, defaulting to empty if fields are null
    final fullName = '${userData!['firstName'] ?? ''} ${userData!['lastName'] ?? ''}'.trim();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 50,
              backgroundColor: AppColors.primaryBlue,
              child: Icon(Icons.person, size: 60, color: AppColors.white),
            ),
            const SizedBox(height: 16),
            Text(
              fullName.isEmpty ? (userData!['full_name'] ?? 'No Name') : fullName,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 32),
            ListTile(
              leading: const Icon(Icons.email, color: AppColors.primaryBlue),
              title: const Text('Email'),
              subtitle: Text(userData!['email'] ?? 'Not available'),
            ),
            ListTile(
              leading: const Icon(Icons.phone, color: AppColors.primaryBlue),
              title: const Text('Phone'),
              subtitle: Text(userData!['phone'] ?? 'Not available'),
            ),
            ListTile(
              leading: const Icon(Icons.location_on, color: AppColors.primaryBlue),
              title: const Text('City'),
              subtitle: Text(userData!['city'] ?? 'Not available'),
            ),
            ListTile(
              leading: const Icon(Icons.school, color: AppColors.primaryBlue),
              title: const Text('Education'),
              subtitle: Text(userData!['education'] ?? 'Not available'),
            ),
            ListTile(
              leading: const Icon(Icons.wc, color: AppColors.primaryBlue),
              title: const Text('Gender'),
              subtitle: Text(userData!['gender'] ?? 'Not available'),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _logout(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 8),
                    Text('Logout'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}