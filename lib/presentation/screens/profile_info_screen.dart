import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart'; 
import '../providers/auth_provider.dart';
import '../../theme/app_colors.dart';

class ProfileInfoScreen extends StatefulWidget {
  const ProfileInfoScreen({super.key});

  @override
  State<ProfileInfoScreen> createState() => _ProfileInfoScreenState();
}

class _ProfileInfoScreenState extends State<ProfileInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().currentUser;
    // Name loads from Firebase
    _nameController = TextEditingController(text: user?.displayName ?? '');
    _phoneController = TextEditingController(text: ''); 
    
    // Fetch the phone number immediately!
    _loadPhoneNumber();
  }

  // --- NEW: Load Phone Number ---
  Future<void> _loadPhoneNumber() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user != null) {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _phoneController.text = prefs.getString('phone_${user.uid}') ?? '';
      });
    }
  }

  // --- UPDATED: Save Profile Logic ---
  void _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      final user = context.read<AuthProvider>().currentUser;
      
      if (user != null) {
        try {
          // 1. Update Name in Firebase Authentication
          await user.updateDisplayName(_nameController.text.trim());
          
          // 2. Save Phone Number securely to local device memory
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('phone_${user.uid}', _phoneController.text.trim());

          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile updated successfully! ✅'),
              backgroundColor: AppColors.primaryGreen,
            ),
          );
        } catch (e) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to update: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile Information'),
        backgroundColor: isDark ? Colors.black : AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField('Full Name', _nameController, Icons.person, isDark),
              const SizedBox(height: 20),
              _buildTextField('Phone Number', _phoneController, Icons.phone, isDark),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, bool isDark) {
    return TextFormField(
      controller: controller,
      style: TextStyle(color: isDark ? Colors.white : Colors.black),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primaryGreen),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}