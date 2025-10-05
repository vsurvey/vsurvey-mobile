import 'package:flutter/material.dart';

class SurveyScreen extends StatefulWidget {
  const SurveyScreen({super.key});

  @override
  State<SurveyScreen> createState() => _SurveyScreenState();
}

class _SurveyScreenState extends State<SurveyScreen> {
  final Map<String, dynamic> _responses = {};
  bool _isLoading = false;

  final List<Map<String, dynamic>> _questions = [
    {'id': 'q1', 'question': 'How satisfied are you with our service?', 'type': 'rating'},
    {'id': 'q2', 'question': 'What is your age group?', 'type': 'multiple_choice', 'options': ['18-25', '26-35', '36-45', '45+']},
    {'id': 'q3', 'question': 'Any additional feedback?', 'type': 'text'},
  ];

  Future<void> _submitSurvey() async {
    setState(() => _isLoading = true);
    
    try {
      // Simulate submission
      await Future.delayed(const Duration(seconds: 1));
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Survey submitted successfully!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to submit: $e')),
        );
      }
    }
    
    setState(() => _isLoading = false);
  }

  Widget _buildQuestion(Map<String, dynamic> question) {
    switch (question['type']) {
      case 'rating':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(question['question']),
            Row(
              children: List.generate(5, (index) => 
                IconButton(
                  icon: Icon(
                    Icons.star,
                    color: (_responses[question['id']] ?? 0) > index ? Colors.orange : Colors.grey,
                  ),
                  onPressed: () => setState(() => _responses[question['id']] = index + 1),
                ),
              ),
            ),
          ],
        );
      
      case 'multiple_choice':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(question['question']),
            ...question['options'].map<Widget>((option) => 
              ListTile(
                leading: Radio<String>(
                  value: option,
                  groupValue: _responses[question['id']],
                  onChanged: (value) => setState(() => _responses[question['id']] = value),
                ),
                title: Text(option),
                onTap: () => setState(() => _responses[question['id']] = option),
              ),
            ).toList(),
          ],
        );
      
      case 'text':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(question['question']),
            TextField(
              onChanged: (value) => _responses[question['id']] = value,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              maxLines: 3,
            ),
          ],
        );
      
      default:
        return Container();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Survey'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                itemCount: _questions.length,
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: _buildQuestion(_questions[index]),
                ),
              ),
            ),
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _submitSurvey,
                    child: const Text('Submit Survey'),
                  ),
          ],
        ),
      ),
    );
  }
}
