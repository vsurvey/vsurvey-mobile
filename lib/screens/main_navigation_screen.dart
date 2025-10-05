import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../models/admin_models.dart' as models;
import '../services/firebase_service.dart';
import '../utils/user_service.dart';
import 'home_screen.dart';
import 'settings_screen.dart';
import 'survey_setup_first_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  // Updated the list to include the new, stateful _SurveyListTab
  final List<Widget> _screens = [
    const HomeScreen(),
    const _SurveyListTab(), // This is the updated survey screen
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: AppColors.primaryBlue,
        unselectedItemColor: AppColors.textLight,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: 'Survey',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

// This is the new widget for the Survey Tab, which now fetches and displays data.
class _SurveyListTab extends StatefulWidget {
  const _SurveyListTab();

  @override
  State<_SurveyListTab> createState() => _SurveyListTabState();
}

class _SurveyListTabState extends State<_SurveyListTab> {
  List<models.Survey> surveys = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSurveys();
  }

  Future<void> _loadSurveys() async {
    if (!mounted) return;
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final userData = await UserService.getUserData();
      final userId = userData['id'];
      final userEmail = userData['email'];

      if (userId != null && userEmail != null) {
        final data = await FirebaseService.getAssignedSurveys(userId, userEmail);
        if (mounted) {
          setState(() {
            surveys = data;
            isLoading = false;
          });
        }
      } else {
        throw Exception('User data not found.');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = e.toString();
          isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assigned Surveys'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return Center(child: Text('Error: $errorMessage'));
    }

    if (surveys.isEmpty) {
      return const Center(
        child: Text(
          'No surveys assigned.',
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadSurveys,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: surveys.length,
        itemBuilder: (context, index) {
          final survey = surveys[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const Icon(Icons.quiz, color: Colors.blue),
              title: Text(
                survey.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: survey.description != null ? Text(survey.description!) : null,
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SurveySetupFirstScreen(survey: survey),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}