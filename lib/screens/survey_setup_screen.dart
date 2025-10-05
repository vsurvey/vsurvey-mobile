import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import '../models/admin_models.dart' as models;
import '../services/firebase_service.dart';
import '../utils/user_service.dart';

class SurveySetupScreen extends StatefulWidget {
  final models.Survey survey;
  final Map<String, dynamic> responses;

  const SurveySetupScreen({
    super.key,
    required this.survey,
    required this.responses,
  });

  @override
  State<SurveySetupScreen> createState() => _SurveySetupScreenState();
}

class _SurveySetupScreenState extends State<SurveySetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _boothController = TextEditingController();
  final _areaController = TextEditingController();
  final _constitutionController = TextEditingController();
  
  bool _isSubmitting = false;
  Position? _currentPosition;

  final List<String> _constitutions = [
    'Alangulam', 'Alandur', 'Alanganallur', 'Alathur', 'Ambur', 'Anavatti', 'Andipatti', 'Anna Nagar',
    'Annur', 'Arakkonam', 'Arani', 'Aranthangi', 'Arcot', 'Ariyalur', 'Aruppukkottai', 'Attur',
    // ... rest of constitutions
  ];

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }

      _currentPosition = await Geolocator.getCurrentPosition();
    } catch (e) {
      print('Error getting location: $e');
    }
  }

  Future<void> _submitSurvey() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isSubmitting) return;

    setState(() => _isSubmitting = true);

    try {
      final userData = await UserService.getUserData();
      final userId = userData['id'];
      final userEmail = userData['email'];

      if (userId != null && userEmail != null) {
        await FirebaseService.submitSurveyResponse(
          surveyId: widget.survey.id,
          userId: userId,
          userEmail: userEmail,
          answers: widget.responses,
          constitution: _constitutionController.text,
          area: _areaController.text,
          boothNumber: int.tryParse(_boothController.text) ?? 0,
          geoCode: GeoPoint(
            _currentPosition?.latitude ?? 0.0,
            _currentPosition?.longitude ?? 0.0,
          ),
        );

        if (mounted) {
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to submit: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() => _isSubmitting = false);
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
        title: Text('Submit ${widget.survey.title}'),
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
                'Location Details',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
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
              _isSubmitting
                  ? const Center(child: CircularProgressIndicator())
                  : CustomButton(
                      text: 'Submit Survey',
                      onPressed: _submitSurvey,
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