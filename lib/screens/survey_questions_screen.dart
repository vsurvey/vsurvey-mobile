// lib/screens/survey_questions_screen.dart

import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_text_field.dart';

class SurveyQuestionsScreen extends StatefulWidget {
  final String constitution;
  final String area;
  final String? boothNumber;
  final VoidCallback onAdd;
  final VoidCallback onStop;

  const SurveyQuestionsScreen({
    super.key,
    required this.constitution,
    required this.area,
    this.boothNumber,
    required this.onAdd,
    required this.onStop,
  });

  @override
  State<SurveyQuestionsScreen> createState() => _SurveyQuestionsScreenState();
}

class _SurveyQuestionsScreenState extends State<SurveyQuestionsScreen> {
  late TextEditingController _mlaController;

  String? _dmkPromise;
  String? _alternative;
  String? _support2026;
  String? _age;
  String? _sex;
  String? _committedToVote;

  @override
  void initState() {
    super.initState();
    // Pre-fill the MLA constituency from the widget's data
    _mlaController = TextEditingController(text: widget.constitution);
  }

  @override
  void dispose() {
    _mlaController.dispose();
    super.dispose();
  }

  Future<void> _submitSurvey() async {
    if (mounted) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Survey Submitted'),
          content: const Text('Your response has been recorded.'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _clearForm();
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  void _clearForm() {
    setState(() {
      _dmkPromise = null;
      _alternative = null;
      _support2026 = null;
      _age = null;
      _sex = null;
      _committedToVote = null;
      // Reset the MLA field to its initial value or clear it
      _mlaController.text = widget.constitution;
    });
  }

  Widget _buildQuestion(String title, List<String> options, String? groupValue, ValueChanged<String?> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
        ),
        ...options.map((option) => RadioListTile<String>(
              title: Text(option),
              value: option,
              groupValue: groupValue,
              onChanged: onChanged,
            )),
        const SizedBox(height: 16),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Survey Questions'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildQuestion(
              'Is current DMK govt fulfilled all their promise? *',
              ['Yes', 'No', 'Dont Know'],
              _dmkPromise,
              (value) => setState(() => _dmkPromise = value),
            ),
            _buildQuestion(
              'Who is best alternative for ruling DMK *',
              ['ADMK+', 'TVK', 'NTK', 'NO one'],
              _alternative,
              (value) => setState(() => _alternative = value),
            ),
            _buildQuestion(
              'Your support in 2026 Election *',
              ['DMK+', 'ADMK+', 'TVK', 'NTK', 'Others'],
              _support2026,
              (value) => setState(() => _support2026 = value),
            ),
            const Text(
              'Your MLA Constituency *',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
            ),
            const SizedBox(height: 8),
            CustomTextField(
              controller: _mlaController,
              labelText: 'MLA Constituency',
              prefixIcon: Icons.location_searching,
            ),
            const SizedBox(height: 16),
            _buildQuestion(
              'Age *',
              ['Less than 25', '25 to 35', '36 to 50', '51 to 70', 'Greater than 70'],
              _age,
              (value) => setState(() => _age = value),
            ),
            _buildQuestion(
              'Sex *',
              ['Male', 'Female', 'Other'],
              _sex,
              (value) => setState(() => _sex = value),
            ),
            _buildQuestion(
              'Are you committed to vote on Election Date *',
              ['Yes', 'No. I Live outside tamilnadu/India', 'No but influence in family/friend circle'],
              _committedToVote,
              (value) => setState(() => _committedToVote = value),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Submit Survey',
                    onPressed: _submitSurvey,
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    widget.onStop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Stop'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}