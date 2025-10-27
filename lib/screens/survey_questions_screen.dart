import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import '../models/admin_models.dart' as models;
import '../services/firebase_service.dart';
import '../utils/user_service.dart';
import '../constants/colors.dart';
import '../widgets/custom_button.dart';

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
    } catch (e) {
      _showLocationDialog();
    }
  }

  void _showLocationDialog() {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: const Row(
          children: [
            Icon(Icons.location_on_outlined, color: AppColors.warning, size: 28),
            SizedBox(width: 16),
            Expanded(
              child: Text(
                'Location Access',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                  fontSize: 22,
                ),
              ),
            ),
          ],
        ),
        content: const Text(
          'Please enable location services to continue with the survey.',
          style: TextStyle(
            color: AppColors.textMedium,
            fontSize: 16,
            height: 1.5,
          ),
        ),
        actions: <Widget>[
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'Continue without location',
                  onPressed: () => Navigator.of(ctx).pop(),
                  isOutlined: true,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CustomButton(
                  text: 'Retry',
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    _getCurrentLocation();
                  },
                ),
              ),
            ],
          ),
        ],
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      ),
    );
  }

  Future<void> _loadQuestions() async {
    try {
      final userData = await UserService.getUserData();
      final userEmail = userData['email'];

      if (userEmail != null) {
        final data = await FirebaseService.getSurveyQuestions(widget.survey.id, userEmail);
        if (mounted) {
          setState(() {
            questions = data;
            isLoading = false;
          });
        }
      } else {
        throw Exception('User email not found');
      }
    } catch (e) {
      if (mounted) {
        setState(() => isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading questions: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _submitSurvey() async {
    if (isSubmitting) return;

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
          setState(() => responses.clear());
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
      if (mounted) setState(() => isSubmitting = false);
    }
  }

  void _stopSurvey() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        title: const Row(
          children: [
            Icon(Icons.exit_to_app, color: AppColors.error, size: 28),
            SizedBox(width: 16),
            Expanded(
              child: Text(
                'Exit Survey',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                  fontSize: 22,
                ),
              ),
            ),
          ],
        ),
        content: const Text(
          'Are you sure you want to exit? All responses for this entry will be lost.',
          style: TextStyle(
            color: AppColors.textMedium,
            fontSize: 16,
            height: 1.5,
          ),
        ),
        actions: <Widget>[
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'Cancel',
                  onPressed: () => Navigator.of(ctx).pop(),
                  isOutlined: true,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: CustomButton(
                  text: 'Exit',
                  onPressed: () {
                    Navigator.of(ctx).pop(); // Close dialog
                    Navigator.of(context).pop(); // Go back to setup screen
                  },
                ),
              ),
            ],
          ),
        ],
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
        titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      ),
    );
  }

  Widget _buildQuestionWidget(models.Question question) {
    switch (question.type) {
      case 'multiple_choice':
      case 'yes_no':
        final options = question.type == 'yes_no' ? ['Yes', 'No'] : question.options!;
        return Column(
          children: options.map((option) =>
            RadioListTile<String>(
              title: Text(option),
              value: option,
              groupValue: responses[question.id],
              onChanged: (value) => setState(() => responses[question.id] = value),
              activeColor: AppColors.primary,
            ),
          ).toList(),
        );

      case 'text':
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: TextField(
            onChanged: (value) => responses[question.id] = value,
            decoration: InputDecoration(
              hintText: 'Your answer...',
              filled: true,
              fillColor: AppColors.background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            maxLines: 3,
          ),
        );

      case 'rating':
        return SizedBox(
          height: 50,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: List.generate(5, (index) {
              final rating = index + 1;
              return GestureDetector(
                onTap: () => setState(() => responses[question.id] = rating),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: responses[question.id] == rating ? AppColors.primary : AppColors.background,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(
                      rating.toString(),
                      style: TextStyle(
                        color: responses[question.id] == rating ? Colors.white : AppColors.textDark,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        );

      default:
        return const Text('Unsupported question type');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: Text(widget.survey.title, style: Theme.of(context).textTheme.titleLarge),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : questions.isEmpty
              ? const Center(child: Text('No questions found for this survey'))
              : Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      color: AppColors.background,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Constitution: $constitution', style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text('Area: $area'),
                          Text('Booth: $boothNumber'),
                        ],
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: questions.length,
                        itemBuilder: (context, index) {
                          final question = questions[index];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.grey.shade200),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Q${index + 1}. ${question.text}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                _buildQuestionWidget(question),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _stopSurvey,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                                side: const BorderSide(color: Colors.red),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text('Exit'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: isSubmitting ? null : _submitSurvey,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: isSubmitting
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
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