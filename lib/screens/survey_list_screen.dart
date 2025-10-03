// lib/screens/survey_list_screen.dart

import 'package:flutter/material.dart';
import '../models/survey_model.dart';
import 'survey_questions_screen.dart';
import '../constants/colors.dart';

class SurveyListScreen extends StatefulWidget {
  final String constitution;
  final String area;

  const SurveyListScreen({
    super.key,
    required this.constitution,
    required this.area,
  });

  @override
  State<SurveyListScreen> createState() => _SurveyListScreenState();
}


class _SurveyListScreenState extends State<SurveyListScreen> {
  final _searchController = TextEditingController();
  late List<Survey> _surveys;
  List<Survey> _filteredSurveys = [];

  @override
  void initState() {
    super.initState();
    _surveys = [
      Survey(id: '1', title: 'Tamil Nadu General Election 2026', constitution: 'Chennai Central', area: 'Anna Nagar'),
      Survey(id: '2', title: 'Public Opinion Poll - Chennai', constitution: 'Chennai South', area: 'Adyar'),
    ];
    _filteredSurveys = _surveys;
    _searchController.addListener(_filterSurveys);
  }

  void _filterSurveys() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredSurveys = _surveys.where((survey) {
        return survey.title.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select a Survey'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search Surveys',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _filteredSurveys.length,
              itemBuilder: (context, index) {
                final survey = _filteredSurveys[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    title: Text(survey.title),
                    trailing: const Icon(Icons.arrow_forward_ios),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SurveyQuestionsScreen(
                            // Pass the data from the setup screen
                            constitution: widget.constitution,
                            area: widget.area,
                            onAdd: () {},
                            onStop: () {
                              Navigator.of(context).pop();
                            },
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}