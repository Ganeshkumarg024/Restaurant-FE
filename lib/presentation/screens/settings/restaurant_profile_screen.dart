import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../../core/theme/app_colors.dart';
import '../../../core/services/storage_service.dart';
import '../../../data/services/restaurant_service.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/custom_button.dart';

class RestaurantProfileScreen extends StatefulWidget {
  const RestaurantProfileScreen({Key? key}) : super(key: key);

  @override
  State<RestaurantProfileScreen> createState() => _RestaurantProfileScreenState();
}

class _RestaurantProfileScreenState extends State<RestaurantProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _restaurantService = RestaurantService();
  
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _zipController = TextEditingController();
  final _gstController = TextEditingController();
  final _fssaiController = TextEditingController();
  
  bool _isLoading = false;
  bool _isInitialLoading = true;
  String? _errorMessage;
  String? _logoUrl;
  File? _selectedLogoFile;
  String? _selectedLogoPath;
  XFile? _selectedLogoXFile;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isInitialLoading = true;
      _errorMessage = null;
    });

    try {
      final profile = await _restaurantService.getRestaurantProfile();
      
      _nameController.text = profile.name;
      _emailController.text = profile.email;
      _phoneController.text = profile.phone;
      _addressController.text = profile.address ?? '';
      _cityController.text = profile.city ?? '';
      _stateController.text = profile.state ?? '';
      _zipController.text = profile.zipCode ?? '';
      _gstController.text = profile.gstNumber ?? '';
      _fssaiController.text = profile.fssaiLicense ?? '';
      
      // Load logo from local storage (base64)
      // Note: We don't use profile.logoUrl because backend requires auth for static files
      _logoUrl = StorageService.getString('restaurant_logo');
      
      setState(() => _isInitialLoading = false);
    } catch (e) {
      setState(() {
        _isInitialLoading = false;
        _errorMessage = 'Failed to load profile: ${e.toString()}';
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipController.dispose();
    _gstController.dispose();
    _fssaiController.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );
      
      if (image != null) {
        setState(() {
          _selectedLogoXFile = image;
          _selectedLogoPath = image.path;
          if (!kIsWeb) {
            _selectedLogoFile = File(image.path);
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick image: ${e.toString()}'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      try {
        final request = UpdateRestaurantProfileRequest(
          name: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          address: _addressController.text.isEmpty ? null : _addressController.text,
          city: _cityController.text.isEmpty ? null : _cityController.text,
          state: _stateController.text.isEmpty ? null : _stateController.text,
          zipCode: _zipController.text.isEmpty ? null : _zipController.text,
          gstNumber: _gstController.text.isEmpty ? null : _gstController.text,
          fssaiLicense: _fssaiController.text.isEmpty ? null : _fssaiController.text,
        );

        // Upload logo if selected - use base64 for web compatibility
        if (_selectedLogoXFile != null) {
          try {
            // Save reference before clearing
            final logoFile = _selectedLogoXFile!;
            
            // Convert to base64 data URL
            final logoDataUrl = await _restaurantService.uploadLogoAsBase64(logoFile);
            
            // Save to local storage
            await StorageService.setString('restaurant_logo', logoDataUrl);
            
            setState(() {
              _logoUrl = logoDataUrl;
              // Clear selected file after successful upload
              _selectedLogoXFile = null;
              _selectedLogoPath = null;
              _selectedLogoFile = null;
            });
            
            // Also try to upload to backend (optional, will fail gracefully)
            try {
              await _restaurantService.uploadLogo(logoFile);
            } catch (e) {
              debugPrint('Backend logo upload failed (using local storage): $e');
            }
          } catch (e) {
            debugPrint('Logo processing failed: $e');
          }
        }

        await _restaurantService.updateRestaurantProfile(request);

        setState(() => _isLoading = false);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile updated successfully'),
              backgroundColor: AppColors.success,
            ),
          );
          
          // Reload profile to get updated data
          await _loadProfile();
        }
      } catch (e) {
        setState(() => _isLoading = false);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to update profile: ${e.toString()}'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    }
  }
  
  // Helper to build full logo URL from path
  String _buildFullLogoUrl(String logoPath) {
    if (logoPath.startsWith('http://') || logoPath.startsWith('https://')) {
      return logoPath;
    }
    final cleanPath = logoPath.startsWith('./') ? logoPath.substring(2) : logoPath;
    return 'https://restaurant-be-qunu.onrender.com//$cleanPath';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Restaurant Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isInitialLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading profile...'),
                ],
              ),
            )
          : _errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: AppColors.error),
                      SizedBox(height: 16),
                      Text(
                        _errorMessage!,
                        style: TextStyle(color: AppColors.error),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _loadProfile,
                        icon: Icon(Icons.refresh),
                        label: Text('Retry'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo Section
              Center(
                child: Stack(
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: _selectedLogoPath != null
                        ? ClipOval(
                            child: kIsWeb
                              ? Image.network(
                                  _selectedLogoPath!,
                                  width: 120,
                                  height: 120,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Icon(
                                      Icons.restaurant,
                                      size: 60,
                                      color: AppColors.primary,
                                    );
                                  },
                                )
                              : Image.file(
                                  _selectedLogoFile!,
                                  width: 120,
                                  height: 120,
                                  fit: BoxFit.cover,
                                ),
                          )
                        : _logoUrl != null
                          ? ClipOval(
                              child: Image.network(
                                _logoUrl!,
                                width: 120,
                                height: 120,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.restaurant,
                                    size: 60,
                                    color: AppColors.primary,
                                  );
                                },
                              ),
                            )
                          : const Icon(
                              Icons.restaurant,
                              size: 60,
                              color: AppColors.primary,
                            ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.camera_alt, color: Colors.white),
                          onPressed: _pickLogo,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Basic Information
              _SectionHeader(title: 'Basic Information'),
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: _nameController,
                label: 'Restaurant Name',
                icon: Icons.store,
                validator: (val) => val?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: _emailController,
                label: 'Email',
                icon: Icons.email,
                keyboardType: TextInputType.emailAddress,
                validator: (val) => val?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: _phoneController,
                label: 'Phone Number',
                icon: Icons.phone,
                keyboardType: TextInputType.phone,
                validator: (val) => val?.isEmpty ?? true ? 'Required' : null,
              ),
              
              const SizedBox(height: 32),
              
              // Address
              _SectionHeader(title: 'Address'),
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: _addressController,
                label: 'Street Address',
                icon: Icons.location_on,
                maxLines: 2,
                validator: (val) => val?.isEmpty ?? true ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(
                      controller: _cityController,
                      label: 'City',
                      icon: Icons.location_city,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildTextField(
                      controller: _stateController,
                      label: 'State',
                      icon: Icons.map,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: _zipController,
                label: 'ZIP Code',
                icon: Icons.pin_drop,
                keyboardType: TextInputType.number,
              ),
              
              const SizedBox(height: 32),
              
              // Legal Information
              _SectionHeader(title: 'Legal Information'),
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: _gstController,
                label: 'GST Number',
                icon: Icons.receipt_long,
              ),
              const SizedBox(height: 16),
              
              _buildTextField(
                controller: _fssaiController,
                label: 'FSSAI License',
                icon: Icons.verified,
              ),
              
              const SizedBox(height: 32),
              
              // Save Button
              SizedBox(
                width: double.infinity,
                child: CustomButton(
                  text: 'Save Changes',
                  onPressed: _saveProfile,
                  isLoading: _isLoading,
                ),
              ),
              
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return CustomTextField(
      controller: controller,
      labelText: label,
      prefixIcon: Icon(icon, color: AppColors.primary),
      keyboardType: keyboardType ?? TextInputType.text,
      maxLines: maxLines,
      validator: validator,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 24,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
