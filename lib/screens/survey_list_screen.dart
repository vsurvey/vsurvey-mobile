import 'package:flutter/material.dart';
import '../models/admin_models.dart' as models;
import '../services/firebase_service.dart';
import '../services/debug_service.dart';
import '../utils/auth_service.dart';
import '../utils/user_service.dart';
import 'survey_questions_screen.dart';

class SurveyListScreen extends StatefulWidget {
  const SurveyListScreen({super.key});

  @override
  State<SurveyListScreen> createState() => _SurveyListScreenState();
}

class _SurveyListScreenState extends State<SurveyListScreen> {
  List<models.Survey> surveys = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSurveys();
  }

  Future<void> _loadSurveys() async {
    try {
      final userData = await UserService.getUserData();
      final userId = userData['id'];
      final userEmail = userData['email'];
      
      print('🚀 Loading surveys for user: $userEmail, ID: $userId');
      
      if (userId != null && userEmail != null) {
        // Debug the database structure
        await DebugService.debugUserPath(userEmail);
        
        final data = await FirebaseService.getAssignedSurveys(userId, userEmail);
        setState(() {
          surveys = data;
          isLoading = false;
        });
      }
    } catch (e) {
      print('❌ Error loading surveys: $e');
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading surveys: ${e.toString()}')),
        );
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
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : surveys.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.assignment, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('No surveys assigned', style: TextStyle(fontSize: 18)),
                    ],
                  ),
                )
              : ListView.builder(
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
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (survey.description != null)
                              Text(survey.description!),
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
                            builder: (context) => SurveyQuestionsScreen(survey: survey),
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}