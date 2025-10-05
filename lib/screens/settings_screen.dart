import 'package:flutter/material.dart';
import '../constants/colors.dart';
import 'profile_details_screen.dart';
import 'survey_setup_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
      ),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.person, color: AppColors.primaryBlue),
            title: const Text('Profile'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileDetailsScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.poll, color: AppColors.primaryBlue),
            title: const Text('Survey Settings'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SurveySetupScreen(surveyId: 'default')),
              );
            },
          ),
          // const ListTile(
          //   leading: Icon(Icons.notifications, color: AppColors.primaryBlue),
          //   title: Text('Notifications'),
          //   trailing: Icon(Icons.arrow_forward_ios),
          // ),
          // const ListTile(
          //   leading: Icon(Icons.language, color: AppColors.primaryBlue),
          //   title: Text('Language'),
          //   trailing: Icon(Icons.arrow_forward_ios),
          // ),
          // const ListTile(
          //   leading: Icon(Icons.security, color: AppColors.primaryBlue),
          //   title: Text('Privacy & Security'),
          //   trailing: Icon(Icons.arrow_forward_ios),
          // ),
          // const ListTile(
          //   leading: Icon(Icons.info, color: AppColors.primaryBlue),
          //   title: Text('About'),
          //   trailing: Icon(Icons.arrow_forward_ios),
          // ),
        ],
      ),
    );
  }
}