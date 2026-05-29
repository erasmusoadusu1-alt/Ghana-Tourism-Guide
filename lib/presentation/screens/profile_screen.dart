import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../providers/auth_provider.dart';
import '../providers/review_provider.dart';
import 'settings_screen.dart';
import 'favorite_places_screen.dart';
import 'recommendations_screen.dart'; 
import 'my_reviews_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isUploading = false;

  Future<void> _pickAndUploadImage() async {
    final user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final picker = ImagePicker();
    // Open the phone or computer gallery
    final XFile? pickedImage = await picker.pickImage(source: ImageSource.gallery);
    
    if (pickedImage == null) return;

    setState(() {
      _isUploading = true;
    });

    try {
      // Setup the Firebase Storage path
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('user_profile_images/${user.uid}.jpg');
          
      // THE FIX: Read the image as raw bytes instead of using a File path!
      final imageBytes = await pickedImage.readAsBytes();
      await storageRef.putData(imageBytes);
      
      // Get the new image URL
      final downloadUrl = await storageRef.getDownloadURL();

      // Update the user's profile
      await user.updatePhotoURL(downloadUrl);
      
      // Refresh the user data to show the new image instantly
      await user.reload();
      setState(() {}); 
      
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error uploading image: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final currentUser = authProvider.currentUser;

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: SingleChildScrollView(
            child: Column(
              children: [
                _buildHeader(context, authProvider, isDark),
                const SizedBox(height: 20),
                _buildMenuSection(context, currentUser != null, isDark),
                const SizedBox(height: 20),
                _buildPrivacyCard(isDark),
                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildHeader(BuildContext context, AuthProvider authProvider, bool isDark) {
    final user = authProvider.currentUser;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 220,
          width: double.infinity,
          decoration: BoxDecoration(
            color: isDark ? Colors.black : const Color(0xFF1B5E20),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ghana Tourism Guide',
                    style: TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Profile',
                    style: TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Manage your account and preferences',
                    style: TextStyle(color: isDark ? Colors.grey[400] : Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
        ),

        Positioned(
          top: 160,
          left: 20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                if (!isDark)
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10, 
                    offset: const Offset(0, 5)
                  ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    // Dynamic Profile Picture Stack
                    Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          radius: 35,
                          backgroundColor: isDark ? Colors.grey[800] : const Color(0xFFE8F5E9),
                          backgroundImage: user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
                          child: user?.photoURL == null 
                              ? Icon(Icons.person, size: 40, color: isDark ? Colors.grey[400] : Colors.grey) 
                              : null,
                        ),
                        // Only show camera icon if user is logged in
                        if (user != null)
                          GestureDetector(
                            onTap: _isUploading ? null : _pickAndUploadImage,
                            child: CircleAvatar(
                              radius: 14,
                              backgroundColor: Colors.green,
                              child: _isUploading 
                                  ? const SizedBox(
                                      width: 14, 
                                      height: 14, 
                                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                                    )
                                  : const Icon(Icons.camera_alt, color: Colors.white, size: 14),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.displayName ?? 'Guest User',
                            style: TextStyle(
                              fontSize: 20, 
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black,
                            ),
                          ),
                          Text(
                            user?.email ?? 'Sign in to sync your data',
                            style: TextStyle(color: isDark ? Colors.grey[400] : Colors.grey, fontSize: 13),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
                // Sign in button only shows if logged out. Stats row is completely gone!
                if (user == null) ...[
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pushNamed(context, '/signin'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark ? Colors.green.shade700 : const Color(0xFF1B5E20),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Sign In', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  )
                ]
              ],
            ),
          ),
        ),
        const SizedBox(height: 300), // Adjusted height since the card is shorter now
      ],
    );
  }

  Widget _buildMenuSection(BuildContext context, bool isLoggedIn, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Account', 
            style: TextStyle(
              fontSize: 18, 
              fontWeight: FontWeight.bold, 
              color: isDark ? Colors.greenAccent : const Color(0xFF1B5E20),
            )
          ),
          const SizedBox(height: 12),
          _buildMenuTile(
            context, 
            Icons.favorite, 
            'View your favorite places', 
            isLoggedIn, 
            isDark,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const FavoritePlacesScreen())),
          ),
          _buildMenuTile(context, Icons.bookmark, 'View your bookings', isLoggedIn, isDark),
          
          _buildMenuTile(
            context, 
            Icons.rate_review, 
            'View your reviews', 
            isLoggedIn, 
            isDark,
            onTap: () {
              final userId = context.read<AuthProvider>().currentUser?.uid;
              if (userId != null) {
                context.read<ReviewProvider>().loadUserReviews(userId);
              }
              Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => const MyReviewsScreen())
              );
            },
          ),
          
          _buildMenuTile(
            context, 
            Icons.location_on, 
            'Personalized recommendations', 
            isLoggedIn, 
            isDark,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const RecommendationsScreen())),
          ),
          
          _buildMenuTile(
            context,
            Icons.settings, 
            'Account settings', 
            true, 
            isDark,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SettingsScreen())),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile(BuildContext context, IconData icon, String title, bool enabled, bool isDark, {VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        enabled: enabled,
        leading: Icon(
          icon, 
          color: enabled 
              ? (isDark ? Colors.greenAccent : const Color(0xFF1B5E20)) 
              : Colors.grey
        ),
        title: Text(
          title, 
          style: TextStyle(
            fontWeight: FontWeight.w500, 
            color: enabled ? (isDark ? Colors.white : Colors.black) : Colors.grey
          )
        ),
        trailing: const Icon(Icons.chevron_right, size: 18),
        onTap: enabled ? onTap : null, 
      ),
    );
  }

  Widget _buildPrivacyCard(bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.verified_user, color: isDark ? Colors.greenAccent : Colors.green),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Your privacy is important. We keep your data safe.',
              style: TextStyle(
                fontSize: 12, 
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
            ),
          ),
          const Icon(Icons.arrow_forward, size: 14),
        ],
      ),
    );
  }
}