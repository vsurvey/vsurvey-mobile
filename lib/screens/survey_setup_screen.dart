import 'package:flutter/material.dart';

import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import 'survey_questions_screen.dart';

class SurveySetupScreen extends StatefulWidget {
  const SurveySetupScreen({super.key});

  @override
  State<SurveySetupScreen> createState() => _SurveySetupScreenState();
}

class _SurveySetupScreenState extends State<SurveySetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _boothController = TextEditingController();
  
  String? _selectedConstitution;
  String? _selectedArea;
  
  final List<String> _constitutions = [
    'North Delhi',
    'South Delhi',
    'East Delhi',
    'West Delhi',
    'Mumbai North',
    'Mumbai South',
    'Chennai Central',
    'Bangalore North',
  ];
  
  final List<String> _areas = [
    'Sector 1',
    'Sector 2', 
    'Gandhi Nagar',
    'Nehru Place',
    'Connaught Place',
    'Karol Bagh',
    'Lajpat Nagar',
    'Rajouri Garden',
  ];

  @override
  void dispose() {
    _boothController.dispose();
    super.dispose();
  }

  void _startSurvey() {
    if (_formKey.currentState!.validate()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SurveyQuestionsScreen(
            constitution: _selectedConstitution!,
            area: _selectedArea!,
            boothNumber: _boothController.text.isEmpty ? null : _boothController.text,
            onAdd: () {},
            onStop: () => Navigator.of(context).pop(),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Survey Setup'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade600, Colors.blue.shade50],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.person, color: Colors.blue.shade600, size: 28),
                          const SizedBox(width: 12),
                          Text(
                            'Survey Settings',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey.shade800,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Please enter the survey location details before proceeding',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            DropdownButtonFormField<String>(
                              initialValue: _selectedConstitution,
                              decoration: InputDecoration(
                                labelText: 'Constitution *',
                                prefixIcon: Icon(Icons.account_balance, color: Colors.blue.shade600),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                filled: true,
                                fillColor: Colors.white,
                              ),
                              items: _constitutions.map((String constitution) {
                                return DropdownMenuItem<String>(
                                  value: constitution,
                                  child: Text(constitution),
                                );
                              }).toList(),
                              onChanged: (String? newValue) {
                                setState(() {
                                  _selectedConstitution = newValue;
                                });
                              },
                              validator: (value) {
                                if (value == null) {
                                  return 'Constitution is required';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            DropdownButtonFormField<String>(
                              initialValue: _selectedArea,
                              decoration: InputDecoration(
                                labelText: 'Area *',
                                prefixIcon: Icon(Icons.location_on, color: Colors.blue.shade600),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                filled: true,
                                fillColor: Colors.white,
                              ),
                              items: _areas.map((String area) {
                                return DropdownMenuItem<String>(
                                  value: area,
                                  child: Text(area),
                                );
                              }).toList(),
                              onChanged: (String? newValue) {
                                setState(() {
                                  _selectedArea = newValue;
                                });
                              },
                              validator: (value) {
                                if (value == null) {
                                  return 'Area is required';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            CustomTextField(
                              controller: _boothController,
                              labelText: 'Booth Number (Optional)',
                              prefixIcon: Icons.how_to_vote,
                              keyboardType: TextInputType.number,
                            ),
                            const SizedBox(height: 32),
                            CustomButton(
                              text: 'Continue to Survey',
                              onPressed: _startSurvey,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}