import 'package:flutter/material.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import '../services/firebase_service.dart';
import '../services/storage_service.dart';
import '../services/image_service.dart';
import '../utils/auth_service.dart';
import '../utils/user_service.dart';
import 'main_navigation_screen.dart';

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

  Future<void> _loadExistingData() async {
    try {
      final userEmail = AuthService.currentUserEmail;
      if (userEmail != null) {
        final userData = await FirebaseService.getFullUserProfile(userEmail);
        if (userData != null) {
          setState(() {
            _nameController.text = userData['full_name'] ?? '';
            _phoneController.text = userData['phone'] ?? '';
            _profilePhotoUrl = userData['profile_photo'];
            _cityController.text = userData['city'] ?? '';
            _selectedGender = userData['gender'];
            _selectedEducation = userData['education'];
          });
        }
      }
    } catch (e) {
      print('Error loading existing data: $e');
    }
  }

  Future<void> _uploadProfilePhoto() async {
    if (_isUploadingPhoto) return;
    
    setState(() => _isUploadingPhoto = true);
    
    try {
      // Try Firebase Storage first, fallback to base64 if it fails
      String? photoUrl;
      
      try {
        final userData = await UserService.getUserData();
        final userId = userData['id'];
        
        if (userId != null) {
          print('Trying Firebase Storage upload...');
          photoUrl = await StorageService.uploadProfilePhoto(userId);
        }
      } catch (storageError) {
        print('Firebase Storage failed: $storageError');
        print('Falling back to base64 conversion...');
        photoUrl = await ImageService.pickAndConvertImage();
      }
      
      if (photoUrl != null && photoUrl.isNotEmpty) {
        print('Photo processing successful');
        if (mounted) {
          setState(() {
            _profilePhotoUrl = photoUrl;
            _isUploadingPhoto = false;
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile photo uploaded successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        print('No photo selected or processing failed');
        if (mounted) {
          setState(() => _isUploadingPhoto = false);
        }
      }
    } catch (e) {
      print('Photo upload error: $e');
      if (mounted) {
        setState(() => _isUploadingPhoto = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to upload photo: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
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
      setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complete Your Profile'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Please complete your profile to continue',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 24),
              
              CustomTextField(
                controller: _nameController,
                labelText: 'Full Name *',
                prefixIcon: Icons.person,
                validator: (value) =>
                    value?.isEmpty == true ? 'Name is required' : null,
              ),
              const SizedBox(height: 16),
              
              CustomTextField(
                controller: _phoneController,
                labelText: 'Phone Number *',
                prefixIcon: Icons.phone,
                keyboardType: TextInputType.phone,
                validator: (value) =>
                    value?.isEmpty == true ? 'Phone number is required' : null,
              ),
              const SizedBox(height: 16),
              
              // Profile Photo Upload Section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    if (_profilePhotoUrl != null)
                      CircleAvatar(
                        radius: 40,
                        backgroundImage: NetworkImage(_profilePhotoUrl!),
                        onBackgroundImageError: (_, __) {},
                      )
                    else
                      const CircleAvatar(
                        radius: 40,
                        child: Icon(Icons.person, size: 40),
                      ),
                    const SizedBox(height: 12),
                    _isUploadingPhoto
                        ? const CircularProgressIndicator()
                        : ElevatedButton.icon(
                            onPressed: _uploadProfilePhoto,
                            icon: const Icon(Icons.upload),
                            label: Text(_profilePhotoUrl != null ? 'Change Photo' : 'Upload Photo'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue.shade600,
                              foregroundColor: Colors.white,
                            ),
                          ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              DropdownButtonFormField<String>(
                value: _selectedGender,
                decoration: InputDecoration(
                  labelText: 'Gender *',
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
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
                prefixIcon: Icons.location_city,
                validator: (value) =>
                    value?.isEmpty == true ? 'City is required' : null,
              ),
              const SizedBox(height: 16),
              
              DropdownButtonFormField<String>(
                value: _selectedEducation,
                decoration: InputDecoration(
                  labelText: 'Education *',
                  prefixIcon: const Icon(Icons.school),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _educationLevels.map((education) => DropdownMenuItem(
                  value: education,
                  child: Text(education),
                )).toList(),
                onChanged: (value) => setState(() => _selectedEducation = value),
                validator: (value) => value == null ? 'Please select education' : null,
              ),
              const SizedBox(height: 32),
              
              _isSubmitting
                  ? const Center(child: CircularProgressIndicator())
                  : CustomButton(
                      text: 'Complete Profile',
                      onPressed: _submitProfile,
                    ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    super.dispose();
  }
}