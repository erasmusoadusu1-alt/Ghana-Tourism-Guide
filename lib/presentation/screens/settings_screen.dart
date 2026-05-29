import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';

// --- IMPORTS FOR NAVIGATION ---
import 'profile_info_screen.dart';
import 'privacy_security_screen.dart';
import 'notifications_settings_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor, 
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. TOP ILLUSTRATION HEADER
            Stack(
              children: [
                Container(
                  height: 300,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage('assets/images/home_header.png'),
                      fit: BoxFit.fill,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.6),
                          Theme.of(context).scaffoldBackgroundColor,
                        ],
                        stops: const [0.4, 0.8, 1.0],
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 8, top: 8),
                    child: Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.arrow_back, 
                            color: themeProvider.isDarkMode ? Colors.white : const Color(0xFF1B5E20), 
                            size: 28),
                          onPressed: () => Navigator.pop(context),
                        ),
                        Text(
                          'Settings',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: themeProvider.isDarkMode ? Colors.white : const Color(0xFF1B5E20),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // 2. SETTINGS SECTIONS
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  _buildSectionTitle('Account'),
                  _buildSettingsGroup([
                    _buildSettingsTile(
                      Icons.person_outline, 
                      'Profile Information',
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileInfoScreen())),
                    ),
                    _buildSettingsTile(
                      Icons.shield_outlined, 
                      'Privacy & Security',
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const PrivacySecurityScreen())),
                    ),
                    _buildSettingsTile(
                      Icons.notifications_none, 
                      'Notifications',
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const NotificationsSettingsScreen())),
                    ),
                  ]),

                  const SizedBox(height: 25),
                  _buildSectionTitle('Preferences'),
                  _buildSettingsGroup([
                    _buildSettingsTile(Icons.language, 'Language', trailingText: 'English'),
                    _buildSettingsTile(Icons.location_on_outlined, 'Default Region', trailingText: 'Ghana'),
                    _buildSwitchTile(Icons.nightlight_outlined, 'Dark Mode', themeProvider),
                  ]),

                  const SizedBox(height: 25),
                  _buildSectionTitle('Support'),
                  _buildSettingsGroup([
                    _buildSettingsTile(
                      Icons.help_outline, 
                      'Help & FAQ',
                      onTap: () => Navigator.pushNamed(context, '/help-faq'),
                    ),
                    _buildSettingsTile(
                      Icons.mail_outline, 
                      'Contact Us',
                      onTap: () => Navigator.pushNamed(context, '/contact-us'),
                    ),
                    // --- NEW: WIRED UP ABOUT PAGE HERE ---
                    _buildSettingsTile(
                      Icons.info_outline, 
                      'About Ghana Tourism Guide', 
                      trailingText: 'v1.0.0',
                      onTap: () => Navigator.pushNamed(context, '/about'),
                    ),
                  ]),

                  const SizedBox(height: 35),

                  // 3. LOG OUT BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        final navigator = Navigator.of(context);
                        await authProvider.signOut();
                        if (!mounted) return;
                        navigator.pop();
                      },
                      icon: const Icon(Icons.logout_rounded, size: 22),
                      label: const Text('Log Out', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFDECEA),
                        foregroundColor: const Color(0xFFD32F2F),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18, 
          fontWeight: FontWeight.bold, 
          color: Theme.of(context).brightness == Brightness.dark ? Colors.greenAccent : const Color(0xFF1B5E20),
        ),
      ),
    );
  }

  Widget _buildSettingsGroup(List<Widget> tiles) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor, 
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: 0.1), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02), 
            blurRadius: 15, 
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(children: tiles),
    );
  }

  Widget _buildSettingsTile(IconData icon, String title, {String? trailingText, VoidCallback? onTap}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDark ? Colors.black26 : const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: isDark ? Colors.greenAccent : const Color(0xFF1B5E20), size: 22),
      ),
      title: Text(
        title, 
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: isDark ? Colors.white : Colors.black87),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null)
            Text(
              trailingText, 
              style: const TextStyle(color: Color(0xFF4CAF50), fontSize: 14, fontWeight: FontWeight.w500),
            ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right, size: 20, color: Colors.grey),
        ],
      ),
      onTap: onTap ?? () {}, 
    );
  }

  Widget _buildSwitchTile(IconData icon, String title, ThemeProvider themeProvider) {
    final isDark = themeProvider.isDarkMode;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDark ? Colors.black26 : const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: isDark ? Colors.greenAccent : const Color(0xFF1B5E20), size: 22),
      ),
      title: Text(
        title, 
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: isDark ? Colors.white : Colors.black87),
      ),
      trailing: Switch(
        value: isDark,
        activeThumbColor: Colors.white,
        activeTrackColor: const Color(0xFF4CAF50),
        onChanged: (val) {
          themeProvider.toggleTheme(val); 
        },
      ),
    );
  }
}