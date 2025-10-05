import 'dart:async';
import 'package:flutter/material.dart';
import '../models/admin_models.dart' as models;
import '../services/firebase_service.dart';
import '../utils/auth_service.dart';
import '../utils/user_service.dart';
import 'login_screen.dart';
import 'survey_setup_first_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  // State variables for user name and survey list
  String userName = "User";
  List<models.Survey> surveys = [];
  bool isLoading = true;
  String? errorMessage;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadData();
    _startAutoRefresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadData(showLoading: false);
    }
  }

  void _startAutoRefresh() {
    // Only auto-refresh every 5 minutes to reduce performance impact
    _refreshTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      if (mounted) {
        print('Auto-refreshing home data...');
        _loadData(showLoading: false);
      }
    });
  }

  // New method to load both user name and surveys
  Future<void> _loadData({bool showLoading = true}) async {
    if (!mounted) return;
    
    if (showLoading) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      // Load user's name
      final name = await UserService.getUserName();
      
      // Load assigned surveys
      final userData = await UserService.getUserData();
      final userId = userData['id'];
      final userEmail = userData['email'];

      if (userId != null && userEmail != null) {
        final surveyData = await FirebaseService.getAssignedSurveys(userId, userEmail);
        if (mounted) {
          // Check for new surveys
          final oldCount = surveys.length;
          final newCount = surveyData.length;
          
          setState(() {
            userName = name;
            surveys = surveyData;
            isLoading = false;
          });
          
          // Show notification for new surveys
          if (!showLoading && newCount > oldCount) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${newCount - oldCount} new survey(s) assigned!'),
                backgroundColor: Colors.green,
              ),
            );
          }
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

  Future<void> _logout(BuildContext context) async {
    await AuthService.logout();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Survey App'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
            tooltip: 'Logout',
          ),
        ],
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Hello $userName',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            _buildSurveyList(),
          ],
        ),
      ),
    );
  }

  // Widget to build the body content based on state
  Widget _buildSurveyList() {
    if (isLoading) {
      return const SliverFillRemaining(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (errorMessage != null) {
      return SliverFillRemaining(
        child: Center(
          child: Text('Error: $errorMessage'),
        ),
      );
    }

    if (surveys.isEmpty) {
      return const SliverFillRemaining(
        child: Center(
          child: Text(
            'No surveys assigned.',
            style: TextStyle(fontSize: 18, color: Colors.grey),
          ),
        ),
      );
    }

    // Display the list of surveys
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final survey = surveys[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: const Icon(Icons.quiz, color: Colors.blue),
                title: Text(
                  survey.title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: survey.description != null
                    ? Text(survey.description!)
                    : null,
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
          childCount: surveys.length,
        ),
      ),
    );
  }
}