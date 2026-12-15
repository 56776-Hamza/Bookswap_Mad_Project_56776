import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/custom_button.dart';
import '../core/widgets/user_avatar.dart';
import '../providers/auth_provider.dart';
import 'city_selection_screen.dart';

/// ---------------------------------------------------------------------------
/// Screen 13: Edit Profile Screen
/// Allows user to edit Full Name, City Location, and Profile Picture URL.
/// Demonstrates Handout Bonus Example: Returning Data from a Screen with `await Navigator.push`
/// ---------------------------------------------------------------------------
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _cityController;
  late TextEditingController _avatarUrlController;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    _nameController = TextEditingController(text: user.name);
    _cityController = TextEditingController(text: user.city);
    _avatarUrlController = TextEditingController(text: user.avatarUrl);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _avatarUrlController.dispose();
    super.dispose();
  }

  /// Handout Bonus Example: Awaits returning data from CitySelectionScreen
  Future<void> _pickCity() async {
    final String? selectedCity = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const CitySelectionScreen()),
    );

    if (!mounted) return;

    if (selectedCity != null && selectedCity.isNotEmpty) {
      setState(() {
        _cityController.text = selectedCity;
      });
    }
  }

  /// Saves modified user profile fields and updates AuthProvider state
  void _saveProfile() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    authProvider.updateProfile(
      name: _nameController.text.trim(),
      city: _cityController.text.trim(),
      avatarUrl: _avatarUrlController.text.trim(),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Profile updated successfully!'),
        backgroundColor: AppColors.primary,
      ),
    );

    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Edit Profile'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Avatar Image Preview with UserAvatar Component
              Center(
                child: Stack(
                  children: [
                    UserAvatar(
                      imageUrl: _avatarUrlController.text,
                      name: _nameController.text.isEmpty ? 'User' : _nameController.text,
                      radius: 50,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // Full Name Text Field
              const Text(
                'Full Name',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
              ),
              const SizedBox(height: 20),

              // Profile Picture URL Text Field (Optional)
              const Text(
                'Profile Picture Link (Optional)',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _avatarUrlController,
                keyboardType: TextInputType.url,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Profile Picture Image Link',
                  hintText: 'Enter image URL or leave empty for initials avatar',
                  prefixIcon: Icon(Icons.image_outlined),
                ),
              ),
              const SizedBox(height: 20),

              // City Location Field with Pick City Action Button
              const Text(
                'City / Area (Privacy Protected)',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _cityController,
                readOnly: true,
                onTap: _pickCity,
                decoration: InputDecoration(
                  labelText: 'City / Area',
                  prefixIcon: const Icon(Icons.location_city_rounded),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                    onPressed: _pickCity,
                  ),
                  helperText: 'Tap to pick city location.',
                ),
              ),
              const SizedBox(height: 40),

              // Save Changes Action Button
              PrimaryButton(
                text: 'Save Changes',
                onPressed: _saveProfile,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
