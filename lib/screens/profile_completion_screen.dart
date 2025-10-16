import 'package:flutter/material.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import '../services/firebase_service.dart';
import '../services/storage_service.dart';
import '../services/image_service.dart';
import '../utils/auth_service.dart';
import '../utils/user_service.dart';
import 'main_navigation_screen.dart';
import '../constants/colors.dart';

class ProfileCompletionScreen extends StatefulWidget {
  const ProfileCompletionScreen({super.key});

  @override
  State<ProfileCompletionScreen> createState() => _ProfileCompletionScreenState();
}

class _ProfileCompletionScreenState extends State<ProfileCompletionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController();

  String? _selectedGender;
  String? _selectedEducation;
  String? _profilePhotoUrl;
  bool _isSubmitting = false;
  bool _isUploadingPhoto = false;

  final List<String> _genders = ['Male', 'Female', 'Other'];
  final List<String> _educationLevels = [
    'High School',
    'Diploma',
    'Bachelor\'s Degree',
    'Master\'s Degree',
    'PhD',
    'Other'
  ];

  @override
  void initState() {
    super.initState();
    _loadExistingData();
  }
  
  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _loadExistingData() async {
    try {
      final userEmail = AuthService.currentUserEmail;
      if (userEmail != null) {
        final userData = await FirebaseService.getFullUserProfile(userEmail);
        if (userData != null && mounted) {
          setState(() {
            _nameController.text = userData['full_name'] ?? '';
            _phoneController.text = userData['phone'] ?? '';
            _profilePhotoUrl = userData['profile_photo'];
            _cityController.text = userData['city'] ?? '';
            
            // Validate gender value
            final gender = userData['gender'];
            _selectedGender = _genders.contains(gender) ? gender : null;
            
            // Validate education value
            final education = userData['education'];
            _selectedEducation = _educationLevels.contains(education) ? education : null;
          });
        }
      }
    } catch (e) {
      // Handle error silently
    }
  }

  // MODIFIED: This function now saves the photo URL to the database immediately.
  Future<void> _uploadProfilePhoto() async {
    if (_isUploadingPhoto) return;
    setState(() => _isUploadingPhoto = true);

    try {
      final userEmail = AuthService.currentUserEmail;
      final userData = await UserService.getUserData();
      final userId = userData['id'];

      if (userId != null && userEmail != null) {
        final photoUrl = await StorageService.uploadProfilePhoto(userId);

        if (photoUrl != null && photoUrl.isNotEmpty && mounted) {
          // Update the UI immediately
          setState(() {
            _profilePhotoUrl = photoUrl;
          });

          // Save the new photo URL to the database
          await FirebaseService.updateUserData(userEmail, {
            'profile_photo': photoUrl,
            'updated_at': DateTime.now(),
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile photo updated!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        throw Exception('User ID or Email not found');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to upload photo: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  Future<void> _submitProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedGender == null || _selectedEducation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select gender and education')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final userEmail = AuthService.currentUserEmail;
      if (userEmail != null) {
        await FirebaseService.updateUserData(userEmail, {
          'full_name': _nameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'profile_photo': _profilePhotoUrl ?? '',
          'gender': _selectedGender,
          'city': _cityController.text.trim(),
          'education': _selectedEducation,
          'is_profile_complete': true,
          'is_active': true,
          'status': 'active',
          'updated_at': DateTime.now(),
        });

        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MainNavigationScreen()),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating profile: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Complete Your Profile', style: Theme.of(context).textTheme.titleLarge),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      backgroundColor: AppColors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'A few more details to get you started.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 32),

              Center(
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.background,
                      backgroundImage: _profilePhotoUrl != null && _profilePhotoUrl!.isNotEmpty
                          ? NetworkImage(_profilePhotoUrl!)
                          : null,
                      child: _profilePhotoUrl == null || _profilePhotoUrl!.isEmpty
                          ? const Icon(Icons.person, size: 50, color: AppColors.textLight)
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _uploadProfilePhoto,
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.primary,
                          child: _isUploadingPhoto
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              CustomTextField(
                controller: _nameController,
                labelText: 'Full Name *',
                prefixIcon: Icons.person_outline,
                validator: (value) => value?.isEmpty == true ? 'Name is required' : null,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _phoneController,
                labelText: 'Phone Number *',
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: (value) => value?.isEmpty == true ? 'Phone number is required' : null,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _genders.contains(_selectedGender) ? _selectedGender : null,
                decoration: _dropdownDecoration('Gender *', Icons.wc_outlined),
                items: _genders.map((gender) => DropdownMenuItem(
                  value: gender,
                  child: Text(gender),
                )).toList(),
                onChanged: (value) => setState(() => _selectedGender = value),
                validator: (value) => value == null ? 'Please select gender' : null,
              ),
              const SizedBox(height: 16),

              CustomTextField(
                controller: _cityController,
                labelText: 'City *',
                prefixIcon: Icons.location_city_outlined,
                validator: (value) => value?.isEmpty == true ? 'City is required' : null,
              ),
              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: _educationLevels.contains(_selectedEducation) ? _selectedEducation : null,
                decoration: _dropdownDecoration('Education *', Icons.school_outlined),
                items: _educationLevels.map((education) => DropdownMenuItem(
                  value: education,
                  child: Text(education),
                )).toList(),
                onChanged: (value) => setState(() => _selectedEducation = value),
                validator: (value) => value == null ? 'Please select education' : null,
              ),
              const SizedBox(height: 40),

              CustomButton(
                text: 'Save & Continue',
                onPressed: _submitProfile,
                isLoading: _isSubmitting,
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _dropdownDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppColors.textLight),
      filled: true,
      fillColor: AppColors.background,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }
}