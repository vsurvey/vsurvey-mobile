import 'package:flutter/material.dart';
import '../models/admin_models.dart' as models;
import '../services/firebase_service.dart';
import '../utils/auth_service.dart';
import '../utils/user_service.dart';

class SurveyQuestionsScreen extends StatefulWidget {
  final models.Survey survey;

  const SurveyQuestionsScreen({
    super.key,
    required this.survey,
  });

  @override
  State<SurveyQuestionsScreen> createState() => _SurveyQuestionsScreenState();
}

class _SurveyQuestionsScreenState extends State<SurveyQuestionsScreen> {
  final PageController _pageController = PageController();
  
  List<models.Question> questions = [];
  Map<String, dynamic> responses = {};
  int currentQuestionIndex = 0;
  bool isLoading = true;
  bool isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadQuestions();
  }

  Future<void> _loadQuestions() async {
    try {
      final data = await FirebaseService.getSurveyQuestions(widget.survey.id, AuthService.clientId);
      setState(() {
        questions = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading questions: ${e.toString()}')),
        );
      }
    }
  }

  void _nextQuestion() {
    if (currentQuestionIndex < questions.length - 1) {
      setState(() => currentQuestionIndex++);
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousQuestion() {
    if (currentQuestionIndex > 0) {
      setState(() => currentQuestionIndex--);
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _submitSurvey() async {
    if (isSubmitting) return;
    
    setState(() => isSubmitting = true);
    
    try {
      final userId = await UserService.getUserId();
      if (userId != null) {
        await FirebaseService.submitSurveyResponse(
          surveyId: widget.survey.id,
          userId: userId,
          clientId: AuthService.clientId,
          responses: responses,
        );
        
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Survey submitted successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit survey: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => isSubmitting = false);
    }
  }

  Widget _buildQuestionWidget(models.Question question) {
    switch (question.type) {
      case 'multiple_choice':
        return Column(
          children: question.options!.map((option) => 
            ListTile(
              leading: Radio<String>(
                value: option,
                groupValue: responses[question.id],
                onChanged: (value) => setState(() => responses[question.id] = value),
              ),
              title: Text(option),
              onTap: () => setState(() => responses[question.id] = option),
            ),
          ).toList(),
        );
      
      case 'text':
        return TextField(
          onChanged: (value) => responses[question.id] = value,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            hintText: 'Enter your answer...',
          ),
          maxLines: 3,
        );
      
      case 'yes_no':
        return Column(
          children: ['Yes', 'No'].map((option) => 
            ListTile(
              leading: Radio<String>(
                value: option,
                groupValue: responses[question.id],
                onChanged: (value) => setState(() => responses[question.id] = value),
              ),
              title: Text(option),
              onTap: () => setState(() => responses[question.id] = option),
            ),
          ).toList(),
        );
      
      case 'rating':
        return Column(
          children: [
            Text('Rate from 1 to 5'),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(5, (index) {
                final rating = index + 1;
                return GestureDetector(
                  onTap: () => setState(() => responses[question.id] = rating),
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: responses[question.id] == rating ? Colors.blue : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Center(
                      child: Text(
                        rating.toString(),
                        style: TextStyle(
                          color: responses[question.id] == rating ? Colors.white : Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ],
        );
      
      default:
        return const Text('Unsupported question type');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    
    if (questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.survey.title)),
        body: const Center(
          child: Text('No questions found for this survey'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.survey.title),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          LinearProgressIndicator(
            value: (currentQuestionIndex + 1) / questions.length,
            backgroundColor: Colors.grey.shade300,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade600),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) => setState(() => currentQuestionIndex = index),
              itemCount: questions.length,
              itemBuilder: (context, index) {
                final question = questions[index];
                return Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Question ${index + 1} of ${questions.length}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        question.text,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Expanded(child: _buildQuestionWidget(question)),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.shade300,
                  blurRadius: 4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: currentQuestionIndex > 0 ? _previousQuestion : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade300,
                    foregroundColor: Colors.black,
                  ),
                  child: const Text('Previous'),
                ),
                ElevatedButton(
                  onPressed: isSubmitting ? null : (
                    currentQuestionIndex < questions.length - 1 ? _nextQuestion : _submitSurvey
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(currentQuestionIndex < questions.length - 1 ? 'Next' : 'Submit'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}