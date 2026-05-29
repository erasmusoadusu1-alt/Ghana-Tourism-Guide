import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('About'),
        backgroundColor: isDark ? Colors.black : AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            // --- APP LOGO / ICON ---
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[900] : const Color(0xFFE8F5E9),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Image.asset(
                'assets/images/ic_launcher.png', // Fallback to an icon if you don't have this asset yet
                width: 80,
                height: 80,
                errorBuilder: (context, error, stackTrace) => Icon(
                  Icons.map_outlined,
                  size: 80,
                  color: isDark ? Colors.greenAccent : AppColors.primaryGreen,
                ),
              ),
            ),
            const SizedBox(height: 24),

            // --- APP TITLE & VERSION ---
            Text(
              'GhanaExplore',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[800] : Colors.grey[200],
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Version 1.0.0',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.grey[300] : Colors.grey[700],
                ),
              ),
            ),
            const SizedBox(height: 40),

            // --- DESCRIPTION ---
            Column(
              children: [
                Text(
                  'GhanaExplore is a context-aware mobile application designed to revolutionize how you experience Ghana. By combining intelligent algorithms with real-time data, the app generates personalized tourism itineraries tailored to your specific interests.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.6,
                    color: isDark ? Colors.grey[300] : Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Whether you are discovering hidden waterfalls, navigating historical sites, or exploring vibrant local markets, GhanaExplore provides seamless offline navigation, smart location-based alerts, and curated insights to ensure every journey is memorable.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.6,
                    color: isDark ? Colors.grey[300] : Colors.grey[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
            
            Divider(color: isDark ? Colors.grey[800] : Colors.grey[300]),
            const SizedBox(height: 24),

            // --- DEVELOPER CREDITS ---
            const Text(
              'Developed By',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Erasmus Ofotsu Adusu',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Diploma in Information Technology Project',
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.greenAccent : AppColors.primaryGreen,
                fontWeight: FontWeight.w500,
              ),
            ),

            const SizedBox(height: 40),

            // --- LEGAL LINKS (Visual Only for now) ---
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: () {},
                  child: const Text('Terms of Service'),
                ),
                const Text(' • ', style: TextStyle(color: Colors.grey)),
                TextButton(
                  onPressed: () {},
                  child: const Text('Privacy Policy'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              '© ${DateTime.now().year} All Rights Reserved.',
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}