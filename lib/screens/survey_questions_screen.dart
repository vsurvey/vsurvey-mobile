import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import '../models/admin_models.dart' as models;
import '../services/firebase_service.dart';
import '../utils/user_service.dart';

class SurveyQuestionsScreen extends StatefulWidget {
  final models.Survey survey;
  final String constitution;
  final String area;
  final int boothNumber;

  const SurveyQuestionsScreen({
    super.key,
    required this.survey,
    required this.constitution,
    required this.area,
    required this.boothNumber,
  });

  @override
  State<SurveyQuestionsScreen> createState() => _SurveyQuestionsScreenState();
}

class _SurveyQuestionsScreenState extends State<SurveyQuestionsScreen> {
  List<models.Question> questions = [];
  Map<String, dynamic> responses = {};
  bool isLoading = true;
  bool isSubmitting = false;
  Position? _currentPosition;
  
  // Editable survey settings
  late String constitution;
  late String area;
  late int boothNumber;

  @override
  void initState() {
    super.initState();
    constitution = widget.constitution;
    area = widget.area;
    boothNumber = widget.boothNumber;
    _loadQuestions();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showLocationDialog();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _showLocationDialog();
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showLocationDialog();
        return;
      }

      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      print('Location obtained: ${_currentPosition?.latitude}, ${_currentPosition?.longitude}');
    } catch (e) {
      print('Error getting location: $e');
      _showLocationDialog();
    }
  }

  void _showLocationDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location Access'),
        content: const Text('Please enable location services to continue with the survey.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _getCurrentLocation();
            },
            child: const Text('Retry'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continue without location'),
          ),
        ],
      ),
    );
  }

  Future<void> _loadQuestions() async {
    try {
      final userData = await UserService.getUserData();
      final userEmail = userData['email'];
      
      if (userEmail != null) {
        final data = await FirebaseService.getSurveyQuestions(widget.survey.id, userEmail);
        setState(() {
          questions = data;
          isLoading = false;
        });
      } else {
        throw Exception('User email not found');
      }
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading questions: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _showSettingsDialog() async {
    final constitutionController = TextEditingController(text: constitution);
    final areaController = TextEditingController(text: area);
    final boothController = TextEditingController(text: boothNumber.toString());

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Survey Settings'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: constitutionController,
                decoration: const InputDecoration(labelText: 'Constitution'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: areaController,
                decoration: const InputDecoration(labelText: 'Area'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: boothController,
                decoration: const InputDecoration(labelText: 'Booth Number'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, {
              'constitution': constitutionController.text,
              'area': areaController.text,
              'boothNumber': int.tryParse(boothController.text) ?? 0,
            }),
            child: const Text('Update'),
          ),
        ],
      ),
    );

    if (result != null) {
      setState(() {
        constitution = result['constitution'];
        area = result['area'];
        boothNumber = result['boothNumber'];
      });
    }
  }

  Future<void> _submitSurvey() async {
    if (isSubmitting) return;
    
    // Check if all questions are answered
    for (var question in questions) {
      if (!responses.containsKey(question.id) || responses[question.id] == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Please answer: ${question.text}')),
        );
        return;
      }
    }
    
    setState(() => isSubmitting = true);
    
    try {
      final userData = await UserService.getUserData();
      final userId = userData['id'];
      final userEmail = userData['email'];

      if (userId != null && userEmail != null) {
        await FirebaseService.submitSurveyResponse(
          surveyId: widget.survey.id,
          userId: userId,
          userEmail: userEmail,
          answers: responses,
          constitution: constitution,
          area: area,
          boothNumber: boothNumber,
          geoCode: GeoPoint(
            _currentPosition?.latitude ?? 0.0,
            _currentPosition?.longitude ?? 0.0,
          ),
        );
        
        if (mounted) {
          // Clear responses for next survey
          setState(() {
            responses.clear();
          });
          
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

  void _stopSurvey() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Stop Survey'),
        content: const Text('Are you sure you want to stop the survey? All unsaved responses will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context); // Go back to setup
              Navigator.pop(context); // Go back to survey list
            },
            child: const Text('Stop'),
          ),
        ],
      ),
    );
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
            const Text('Rate from 1 to 5'),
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
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: _showSettingsDialog,
            tooltip: 'Survey Settings',
          ),
        ],
      ),
      body: Column(
        children: [
          // Survey info header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.blue.shade50,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Constitution: $constitution', style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('Area: $area'),
                Text('Booth: $boothNumber'),
              ],
            ),
          ),
          // Questions list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: questions.length,
              itemBuilder: (context, index) {
                final question = questions[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Q${index + 1}. ${question.text}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildQuestionWidget(question),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          // Bottom buttons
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
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _stopSurvey,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Stop Survey'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: isSubmitting ? null : _submitSurvey,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    child: isSubmitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Submit Survey'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}