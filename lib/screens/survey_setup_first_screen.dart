import 'package:flutter/material.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import '../models/admin_models.dart' as models;
import 'survey_questions_screen.dart';

class SurveySetupFirstScreen extends StatefulWidget {
  final models.Survey survey;

  const SurveySetupFirstScreen({
    super.key,
    required this.survey,
  });

  @override
  State<SurveySetupFirstScreen> createState() => _SurveySetupFirstScreenState();
}

class _SurveySetupFirstScreenState extends State<SurveySetupFirstScreen> {
  final _formKey = GlobalKey<FormState>();
  final _boothController = TextEditingController();
  final _areaController = TextEditingController();
  final _constitutionController = TextEditingController();

  final List<String> _constitutions = [
    'Alangulam', 'Alandur', 'Alanganallur', 'Alathur', 'Ambur', 'Anavatti', 'Andipatti', 'Anna Nagar',
    'Annur', 'Arakkonam', 'Arani', 'Aranthangi', 'Arcot', 'Ariyalur', 'Aruppukkottai', 'Attur',
    'Avanashi', 'Avadi', 'Bargur', 'Bhavani', 'Bodinayakanur', 'Bhuvanagiri', 'Budalur', 'Chepauk-Thiruvallikeni',
    'Cheranmahadevi', 'Chennai Central', 'Chennai North', 'Chennai South', 'Chengalpattu', 'Cheyyar', 'Chidambaram',
  ];

  @override
  void dispose() {
    _boothController.dispose();
    _areaController.dispose();
    _constitutionController.dispose();
    super.dispose();
  }

  void _startSurvey() {
    if (_formKey.currentState!.validate()) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => SurveyQuestionsScreen(
            survey: widget.survey,
            constitution: _constitutionController.text,
            area: _areaController.text,
            boothNumber: int.tryParse(_boothController.text) ?? 0,
          ),
        ),
      );
    }
  }

  Future<void> _showConstitutionSearch() async {
    final selected = await showDialog<String>(
      context: context,
      builder: (context) => _SearchableDialog(
        items: _constitutions,
        title: 'Select Constitution',
      ),
    );

    if (selected != null) {
      setState(() {
        _constitutionController.text = selected;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Setup - ${widget.survey.title}'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Survey Location Setup',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Please configure the survey location details before starting.',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _constitutionController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Constitution *',
                  prefixIcon: const Icon(Icons.account_balance),
                  suffixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onTap: _showConstitutionSearch,
                validator: (value) =>
                    value?.isEmpty == true ? 'Please select a constitution' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _areaController,
                labelText: 'Area *',
                prefixIcon: Icons.location_on,
                validator: (value) =>
                    value?.isEmpty == true ? 'Area is required' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _boothController,
                labelText: 'Booth Number',
                prefixIcon: Icons.how_to_vote,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 32),
              CustomButton(
                text: 'Start Survey',
                onPressed: _startSurvey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchableDialog extends StatefulWidget {
  final List<String> items;
  final String title;

  const _SearchableDialog({required this.items, required this.title});

  @override
  State<_SearchableDialog> createState() => _SearchableDialogState();
}

class _SearchableDialogState extends State<_SearchableDialog> {
  String _query = '';
  late List<String> _filteredItems;

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
  }

  void _filterItems(String query) {
    setState(() {
      _query = query;
      _filteredItems = widget.items
          .where((item) => item.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              onChanged: _filterItems,
              decoration: const InputDecoration(
                labelText: 'Search',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _filteredItems.length,
                itemBuilder: (context, index) {
                  final item = _filteredItems[index];
                  return ListTile(
                    title: Text(item),
                    onTap: () => Navigator.of(context).pop(item),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}