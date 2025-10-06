import 'package:flutter/material.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/custom_button.dart';
import '../services/firebase_service.dart';
import '../services/storage_service.dart';
import '../services/image_service.dart';
import '../utils/auth_service.dart';
import '../utils/user_service.dart';
import '../constants/colors.dart';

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
  String? _localProfilePhotoBase64; // To hold the local image
  bool _isLoading = true;
  bool _isUpdating = false;
  bool _isPickingPhoto = false;

  final List<String> _genders = ['Male', 'Female', 'Other'];
  final List<String> _educationLevels = [
    'High School', 'Diploma', 'Bachelor\'s Degree', 'Master\'s Degree', 'PhD', 'Other'
  ];

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    setState(() => _isLoading = true);
    try {
      final userEmail = AuthService.currentUserEmail;
      final localPhoto = await UserService.getProfilePhoto();
      
      if (userEmail != null) {
        final userData = await FirebaseService.getFullUserProfile(userEmail);
        if (userData != null && mounted) {
          setState(() {
            _nameController.text = userData['full_name'] ?? '';
            _emailController.text = userData['email'] ?? '';
            _phoneController.text = userData['phone'] ?? '';
            _profilePhotoUrl = userData['profile_photo'];
            _cityController.text = userData['city'] ?? '';
            _selectedGender = userData['gender'];
            _selectedEducation = userData['education'];
            _localProfilePhotoBase64 = localPhoto;
          });
        }
      }
    } catch (e) {
      // Handle error
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }
  
  // Renamed to better reflect its function
  Future<void> _pickProfilePhoto() async {
    if (_isPickingPhoto) return;
    setState(() => _isPickingPhoto = true);
    
    try {
      final base64String = await ImageService.pickAndConvertImage();
      if (base64String != null && mounted) {
        await UserService.saveProfilePhoto(base64String);
        setState(() {
          _localProfilePhotoBase64 = base64String;
          _profilePhotoUrl = null; // Prioritize local image
        });
      }
    } catch (e) {
      // Handle error
    } finally {
      if (mounted) setState(() => _isPickingPhoto = false);
    }
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isUpdating = true);

    try {
      final userEmail = AuthService.currentUserEmail;
      String? finalPhotoUrl = _profilePhotoUrl;

      // Check if there's a local image to upload
      if (_localProfilePhotoBase64 != null && userEmail != null) {
        final userId = await UserService.getUserId();
        if (userId != null) {
          finalPhotoUrl = await StorageService.uploadProfilePhoto(userId);
          if(finalPhotoUrl != null) {
            await UserService.saveProfilePhoto(''); // Clear local photo after upload
          }
        }
      }

      if (userEmail != null) {
        await FirebaseService.updateUserData(userEmail, {
          'full_name': _nameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'profile_photo': finalPhotoUrl ?? '',
          'gender': _selectedGender,
          'city': _cityController.text.trim(),
          'education': _selectedEducation,
          'is_profile_complete': true,
          'updated_at': DateTime.now(),
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated successfully!'), backgroundColor: Colors.green),
          );
        }
      }
    } catch (e) {
      // Handle error
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Determine which image to show: local base64 or network URL
    ImageProvider? profileImage;
    if (_localProfilePhotoBase64 != null && _localProfilePhotoBase64!.isNotEmpty) {
      profileImage = ImageService.decodeBase64Image(_localProfilePhotoBase64);
    } else if (_profilePhotoUrl != null && _profilePhotoUrl!.isNotEmpty) {
      profileImage = NetworkImage(_profilePhotoUrl!);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Profile Details', style: Theme.of(context).textTheme.titleLarge),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.textDark,
        elevation: 0,
      ),
      backgroundColor: AppColors.white,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    Center(
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: AppColors.background,
                            backgroundImage: profileImage,
                            child: profileImage == null
                                ? const Icon(Icons.person, size: 50, color: AppColors.textLight)
                                : null,
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: GestureDetector(
                              onTap: _pickProfilePhoto,
                              child: CircleAvatar(
                                radius: 18,
                                backgroundColor: AppColors.primaryBlue,
                                child: _isPickingPhoto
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
                    // ... rest of the form fields remain the same ...
                    CustomTextField(
                      controller: _nameController,
                      labelText: 'Full Name *',
                      prefixIcon: Icons.person_outline,
                      validator: (value) => value?.isEmpty == true ? 'Name is required' : null,
                    ),
                    const SizedBox(height: 16),

                    CustomTextField(
                      controller: _emailController,
                      labelText: 'Email',
                      prefixIcon: Icons.email_outlined,
                      enabled: false,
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
                      value: _selectedGender,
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
                      value: _selectedEducation,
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
                      text: 'Update Profile',
                      onPressed: _updateProfile,
                      isLoading: _isUpdating,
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

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    super.dispose();
  }
}