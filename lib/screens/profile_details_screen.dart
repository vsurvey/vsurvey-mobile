import 'package:flutter/material.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import '../services/firebase_service.dart';
import '../services/storage_service.dart';
import '../utils/auth_service.dart';
import '../utils/user_service.dart';

class ProfileDetailsScreen extends StatefulWidget {
  const ProfileDetailsScreen({super.key});

  @override
  State<ProfileDetailsScreen> createState() => _ProfileDetailsScreenState();
}

class _ProfileDetailsScreenState extends State<ProfileDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController();
  
  String? _selectedGender;
  String? _selectedEducation;
  String? _profilePhotoUrl;
  bool _isLoading = true;
  bool _isUpdating = false;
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
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      final userEmail = AuthService.currentUserEmail;
      if (userEmail != null) {
        final userData = await FirebaseService.getFullUserProfile(userEmail);
        if (userData != null) {
          setState(() {
            _nameController.text = userData['full_name'] ?? '';
            _emailController.text = userData['email'] ?? '';
            _phoneController.text = userData['phone'] ?? '';
            _profilePhotoUrl = userData['profile_photo'];
            _cityController.text = userData['city'] ?? '';
            _selectedGender = userData['gender'];
            _selectedEducation = userData['education'];
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading profile: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedGender == null || _selectedEducation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select gender and education')),
      );
      return;
    }

    setState(() => _isUpdating = true);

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
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile updated successfully!'),
              backgroundColor: Colors.green,
            ),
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
      setState(() => _isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile Details'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Profile Photo Upload Section
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    if (_profilePhotoUrl != null && _profilePhotoUrl!.isNotEmpty)
                      CircleAvatar(
                        radius: 50,
                        backgroundImage: NetworkImage(_profilePhotoUrl!),
                        onBackgroundImageError: (_, __) {},
                      )
                    else
                      const CircleAvatar(
                        radius: 50,
                        child: Icon(Icons.person, size: 50),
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
                controller: _emailController,
                labelText: 'Email',
                prefixIcon: Icons.email,
                enabled: false, // Email is not editable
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
              
              _isUpdating
                  ? const CircularProgressIndicator()
                  : CustomButton(
                      text: 'Update Profile',
                      onPressed: _updateProfile,
                    ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _uploadProfilePhoto() async {
    if (_isUploadingPhoto) return;
    
    setState(() => _isUploadingPhoto = true);
    
    try {
      final userData = await UserService.getUserData();
      final userId = userData['id'];
      
      if (userId != null) {
        final photoUrl = await StorageService.uploadProfilePhoto(userId);
        
        if (photoUrl != null && photoUrl.isNotEmpty) {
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
          if (mounted) {
            setState(() => _isUploadingPhoto = false);
          }
        }
      } else {
        throw Exception('User ID not found');
      }
    } catch (e) {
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

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    super.dispose();
  }
}