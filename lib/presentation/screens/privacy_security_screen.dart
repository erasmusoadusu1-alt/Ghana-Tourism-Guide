import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // <-- Added for saving toggles
import 'package:firebase_auth/firebase_auth.dart'; // <-- Added for password & delete account
import '../../theme/app_colors.dart';

class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({super.key});

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  bool _locationEnabled = true;
  bool _publicProfile = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  // --- 1. LOAD & SAVE TOGGLES ---
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _locationEnabled = prefs.getBool('pref_location') ?? true;
      _publicProfile = prefs.getBool('pref_public_profile') ?? true;
    });
  }

  Future<void> _toggleLocation(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _locationEnabled = value);
    await prefs.setBool('pref_location', value);
  }

  Future<void> _togglePublicProfile(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _publicProfile = value);
    await prefs.setBool('pref_public_profile', value);
  }

  // --- 2. CHANGE PASSWORD LOGIC ---
  Future<void> _changePassword() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && user.email != null) {
      try {
        await FirebaseAuth.instance.sendPasswordResetEmail(email: user.email!);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password reset email sent! Check your inbox. 📧'),
            backgroundColor: AppColors.primaryGreen,
          ),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    }
  }

  // --- 3. DELETE ACCOUNT LOGIC ---
  Future<void> _deleteAccount() async {
    final user = FirebaseAuth.instance.currentUser;
    
    // Show a safety warning dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account?', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
        content: const Text('Are you sure you want to permanently delete your account? This action cannot be undone and all your saved data will be lost.'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && user != null) {
      try {
        await user.delete();
        if (!mounted) return;
        // Kicks the user back to the login screen
        Navigator.of(context).popUntil((route) => route.isFirst);
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error: Please log out and log back in before deleting your account.'), 
            backgroundColor: Colors.red
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy & Security'),
        backgroundColor: isDark ? Colors.black : AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Location Services'),
            subtitle: const Text('Allows the app to show nearby attractions'),
            value: _locationEnabled,
            activeTrackColor: AppColors.primaryGreen,
            activeThumbColor: Colors.white,
            onChanged: _toggleLocation, // Wired up
          ),
          SwitchListTile(
            title: const Text('Public Reviews'),
            subtitle: const Text('Allow others to see your name on reviews'),
            value: _publicProfile,
            activeTrackColor: AppColors.primaryGreen,
            activeThumbColor: Colors.white,
            onChanged: _togglePublicProfile, // Wired up
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.lock_reset, color: Colors.orange),
            title: const Text('Change Password'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _changePassword, // Wired up
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text('Delete Account', style: TextStyle(color: Colors.red)),
            onTap: _deleteAccount, // Wired up
          ),
        ],
      ),
    );
  }
}