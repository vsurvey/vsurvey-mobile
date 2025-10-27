import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import '../models/admin_models.dart' as models;
import '../services/firebase_service.dart';
import '../utils/user_service.dart';
import '../constants/colors.dart';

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
  }

  Future<bool> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (kIsWeb) {
          _showLocationPermissionPage();
        } else {
          _showLocationRequiredDialog('Location services are disabled. Please enable location services.');
        }
        return false;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (kIsWeb) {
            _showLocationPermissionPage();
          } else {
            _showLocationRequiredDialog('Location permission is required to submit surveys.');
          }
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _showLocationRequiredDialog('Location permission is permanently denied. Please enable it in settings.');
        return false;
      }

      _currentPosition = await Geolocator.getCurrentPosition();
      return true;
    } catch (e) {
      if (kIsWeb) {
        _showLocationPermissionPage();
      } else {
        _showLocationRequiredDialog('Error getting location: ${e.toString()}');
      }
      return false;
    }
  }

  void _showLocationRequiredDialog(String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Location Required'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _submitSurvey();
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _showLocationPermissionPage() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => _LocationPermissionPage(
          onRetry: () {
            Navigator.of(context).pop();
            _submitSurvey();
          },
          onCancel: () {
            Navigator.of(context).pop();
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  Future<void> _submitSurvey() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isSubmitting) return;

    setState(() => _isSubmitting = true);

    // Check and request location permission when submit is pressed
    bool locationObtained = await _getCurrentLocation();
    
    if (!locationObtained || _currentPosition == null) {
      setState(() => _isSubmitting = false);
      return;
    }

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
  late List<String> _filteredItems;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
    _searchController.addListener(() {
      _filterItems(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterItems(String query) {
    setState(() {
      _filteredItems = widget.items
          .where((item) => item.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(
        widget.title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          color: AppColors.textDark,
          fontSize: 22,
        ),
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: MediaQuery.of(context).size.height * 0.6,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(
              controller: _searchController,
              labelText: 'Search',
              prefixIcon: Icons.search,
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _filteredItems.isEmpty
                  ? const Center(
                      child: Text(
                        'No items found.',
                        style: TextStyle(color: AppColors.textLight),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: _filteredItems.length,
                      itemBuilder: (context, index) {
                        final item = _filteredItems[index];
                        return ListTile(
                          title: Text(item, style: const TextStyle(color: AppColors.textMedium)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          onTap: () => Navigator.of(context).pop(item),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: CustomButton(
            text: 'Cancel',
            onPressed: () => Navigator.of(context).pop(),
            isOutlined: true,
          ),
        ),
      ],
      actionsPadding: EdgeInsets.zero,
      contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
      titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
    );
  }
}

class _LocationPermissionPage extends StatelessWidget {
  final VoidCallback onRetry;
  final VoidCallback onCancel;

  const _LocationPermissionPage({
    required this.onRetry,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Location Permission Required'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.location_off,
              size: 80,
              color: AppColors.error,
            ),
            const SizedBox(height: 24),
            const Text(
              'Location Access Required',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            const Text(
              'This survey requires your location to ensure data accuracy. Please enable location access in your browser settings and try again.',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textMedium,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onCancel,
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onRetry,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                    ),
                    child: const Text('Try Again'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}