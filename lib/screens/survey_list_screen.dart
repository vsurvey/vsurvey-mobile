import 'dart:async';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:survey_person_login_page/constants/colors.dart';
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
        print('📊 Survey data received: ${data.map((s) => '${s.id}: ${s.title}').toList()}');
        
        if (mounted) {
          // Check if new surveys were added
          final oldCount = surveys.length;
          final newCount = data.length;
          
          setState(() {
            surveys = data;
            isLoading = false;
          });
          print('📊 UI updated with ${surveys.length} surveys');
          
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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        title: const Text(
          'My Surveys',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            child: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.refresh_rounded, size: 20),
              ),
              onPressed: () => _loadSurveys(),
              tooltip: 'Refresh Surveys',
            ),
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
      color: AppColors.primary,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: surveys.length,
        itemBuilder: (context, index) {
          final survey = surveys[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.black,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SurveySetupFirstScreen(survey: survey),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.black,
                            width: 1,
                          ),
                        ),
                        child: const Icon(
                          Icons.poll_rounded,
                          color: AppColors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              survey.title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                            if (survey.description != null &&
                                survey.description!.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                survey.description!,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textMedium,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.accent.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${survey.questionIds.length} Questions',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.accent,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Created: ${survey.createdAt.toString().split(' ')[0]}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textLight,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.black,
                            width: 1,
                          ),
                        ),
                        child: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          color: AppColors.black,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}