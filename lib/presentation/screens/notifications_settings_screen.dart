import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart'; // <-- ADDED FOR SAVING
import '../../theme/app_colors.dart';

class NotificationsSettingsScreen extends StatefulWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  State<NotificationsSettingsScreen> createState() => _NotificationsSettingsScreenState();
}

class _NotificationsSettingsScreenState extends State<NotificationsSettingsScreen> {
  bool _pushNotifications = true;
  bool _travelTips = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  // --- 1. LOAD SAVED PREFERENCES ---
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _pushNotifications = prefs.getBool('pref_push_notifications') ?? true;
      _travelTips = prefs.getBool('pref_travel_tips') ?? false;
    });
  }

  // --- 2. SAVE BOOKING UPDATES ---
  Future<void> _togglePushNotifications(bool? value) async {
    if (value == null) return;
    
    final prefs = await SharedPreferences.getInstance();
    setState(() => _pushNotifications = value);
    await prefs.setBool('pref_push_notifications', value);
  }

  // --- 3. SAVE TRAVEL TIPS ---
  Future<void> _toggleTravelTips(bool? value) async {
    if (value == null) return;

    final prefs = await SharedPreferences.getInstance();
    setState(() => _travelTips = value);
    await prefs.setBool('pref_travel_tips', value);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: isDark ? Colors.black : AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          CheckboxListTile(
            title: const Text('Booking Updates'),
            subtitle: const Text('Get notified when your visit is confirmed'),
            value: _pushNotifications,
            activeColor: AppColors.primaryGreen,
            onChanged: _togglePushNotifications, // <-- Wired up
          ),
          CheckboxListTile(
            title: const Text('Travel Tips & News'),
            subtitle: const Text('Occasional updates on new sites in Ghana'),
            value: _travelTips,
            activeColor: AppColors.primaryGreen,
            onChanged: _toggleTravelTips, // <-- Wired up
          ),
        ],
      ),
    );
  }
}