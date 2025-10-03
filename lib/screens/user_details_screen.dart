import 'package:flutter/material.dart';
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

  void _submitDetails() {
    if (_formKey.currentState!.validate()) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainNavigationScreen()),
      );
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}