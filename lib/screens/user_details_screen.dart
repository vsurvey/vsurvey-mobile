import 'package:flutter/material.dart';
import '../services/firebase_service.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import 'main_navigation_screen.dart';
import '../constants/colors.dart';

class UserDetailsScreen extends StatefulWidget {
  final String email;

  const UserDetailsScreen({super.key, required this.email});

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fnameController = TextEditingController();
  final _lnameController = TextEditingController();
  final _educationController = TextEditingController();
  final _cityController = TextEditingController();
  late TextEditingController _emailController;
  final _phoneController = TextEditingController();
  String? _selectedGender;
  bool _isLoading = false;

  final List<String> _genders = ['Male', 'Female', 'Other'];

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.email);
  }

  @override
  void dispose() {
    _fnameController.dispose();
    _lnameController.dispose();
    _educationController.dispose();
    _cityController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // This is the updated, working submit function
  Future<void> _submitDetails() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userData = {
        'firstName': _fnameController.text.trim(),
        'lastName': _lnameController.text.trim(),
        'education': _educationController.text.trim(),
        'city': _cityController.text.trim(),
        'phone': _phoneController.text.trim(),
        'gender': _selectedGender,
        'full_name': '${_fnameController.text.trim()} ${_lnameController.text.trim()}',
        'is_first_time': false, // Mark profile as complete
      };

      // Call Firebase to update the data
      await FirebaseService.updateUserData(widget.email, userData);

      if (mounted) {
        // Navigate to the main app after successful submission
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const MainNavigationScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save details: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Your Profile'),
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: AppColors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CustomTextField(
                controller: _fnameController,
                labelText: 'First Name *',
                prefixIcon: Icons.person,
                validator: (value) =>
                    value!.isEmpty ? 'First name is required' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _lnameController,
                labelText: 'Last Name *',
                prefixIcon: Icons.person_outline,
                validator: (value) =>
                    value!.isEmpty ? 'Last name is required' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _educationController,
                labelText: 'Education *',
                prefixIcon: Icons.school,
                validator: (value) =>
                    value!.isEmpty ? 'Education is required' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _cityController,
                labelText: 'Native City *',
                prefixIcon: Icons.location_city,
                validator: (value) =>
                    value!.isEmpty ? 'Native city is required' : null,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _emailController,
                labelText: 'Email *',
                prefixIcon: Icons.email,
                enabled: false,
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _phoneController,
                labelText: 'Phone Number *',
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
                validator: (value) =>
                    value!.isEmpty ? 'Phone number is required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedGender,
                decoration: InputDecoration(
                  labelText: 'Gender *',
                  prefixIcon: const Icon(Icons.wc),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _genders.map((String gender) {
                  return DropdownMenuItem<String>(
                    value: gender,
                    child: Text(gender),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _selectedGender = newValue;
                  });
                },
                validator: (value) =>
                    value == null ? 'Gender is required' : null,
              ),
              const SizedBox(height: 32),
              CustomButton(
                text: 'Submit',
                onPressed: _submitDetails,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}