import 'dart:async';
import 'dart:async';
import 'package:flutter/material.dart';
import '../models/admin_models.dart' as models;
import '../services/firebase_service.dart';
import '../utils/auth_service.dart';
import '../utils/user_service.dart';
import 'survey_setup_first_screen.dart';

class SurveyListScreen extends StatefulWidget {
  const SurveyListScreen({super.key});

  @override
  State<SurveyListScreen> createState() => _SurveyListScreenState();
}

class _SurveyListScreenState extends State<SurveyListScreen> with WidgetsBindingObserver {
  List<models.Survey> surveys = [];
  bool isLoading = true;
  String? errorMessage;
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSurveys();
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
      _loadSurveys(); // Refresh when app comes to foreground
    }
  }

  void _startAutoRefresh() {
    // Only auto-refresh every 5 minutes to reduce performance impact
    _refreshTimer = Timer.periodic(const Duration(minutes: 5), (timer) {
      if (mounted) {
        print('Auto-refreshing surveys...');
        _loadSurveys(showLoading: false);
      }
    });
  }

  Future<void> _loadSurveys({bool showLoading = true}) async {
    if (!mounted) return;

    if (showLoading) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final userData = await UserService.getUserData();
      final userId = userData['id'];
      final userEmail = userData['email'];

      if (userId != null && userEmail != null) {
        final data = await FirebaseService.getAssignedSurveys(userId, userEmail);
        print('📊 Survey refresh: Found ${data.length} surveys (was ${surveys.length})');
        
        if (mounted) {
          // Check if new surveys were added
          final oldCount = surveys.length;
          final newCount = data.length;
          
          setState(() {
            surveys = data;
            isLoading = false;
          });
          
          // Show notification if new surveys found
          if (!showLoading && newCount > oldCount) {
            print('🎉 New surveys detected: ${newCount - oldCount}');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${newCount - oldCount} new survey(s) assigned!'),
                backgroundColor: Colors.green,
                action: SnackBarAction(
                  label: 'View',
                  onPressed: () {},
                ),
              ),
            );
          }
        }
      } else {
        throw Exception('User ID or Email not found in local storage.');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          errorMessage = 'Failed to load surveys: ${e.toString()}';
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
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _loadSurveys(),
            tooltip: 'Refresh Surveys',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _loadSurveys(),
        child: _buildBody(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          print('Manual refresh triggered');
          _loadSurveys();
        },
        backgroundColor: Colors.blue.shade600,
        child: const Icon(Icons.refresh, color: Colors.white),
        tooltip: 'Refresh Surveys',
      ),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 60),
              const SizedBox(height: 16),
              const Text(
                'An Error Occurred',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _loadSurveys,
                icon: const Icon(Icons.refresh),
                label: const Text('Try Again'),
              )
            ],
          ),
        ),
      );
    }

    if (surveys.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No surveys assigned at the moment.',
                style: TextStyle(fontSize: 18)),
          ],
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
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: ListTile(
              leading: const Icon(Icons.quiz, color: Colors.blue),
              title: Text(
                survey.title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (survey.description != null &&
                      survey.description!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(survey.description!),
                    ),
                  const SizedBox(height: 4),
                  Text(
                    'Created: ${survey.createdAt.toString().split(' ')[0]}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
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