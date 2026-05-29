import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class HelpFaqScreen extends StatelessWidget {
  const HelpFaqScreen({super.key});

  // Dummy data for our FAQs
  final List<Map<String, String>> _faqs = const [
    {
      'question': 'How do I save a place for later?',
      'answer': 'You can save any destination by tapping the heart icon on the place details screen. It will be saved to your Favorites list for easy access.'
    },
    {
      'question': 'Are the maps available offline?',
      'answer': 'Currently, you need an internet connection to load the maps and search for new places. Offline support is planned for a future update!'
    },
    {
      'question': 'How do I leave a review?',
      'answer': 'Navigate to the details screen of any place you have visited, scroll down to the Reviews section, and tap the "Add Review" button.'
    },
    {
      'question': 'Who can see my reviews?',
      'answer': 'You can control this in your Privacy Settings! You can choose to make your reviews public to help other travelers, or keep them completely private just for yourself.'
    },
    {
      'question': 'How do I change my app theme?',
      'answer': 'The app automatically matches your phone\'s system settings (Dark or Light mode). You can change this in your phone\'s main display settings.'
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & FAQ'),
        backgroundColor: isDark ? Colors.black : AppColors.primaryGreen,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _faqs.length,
        itemBuilder: (context, index) {
          return Card(
            elevation: 1,
            margin: const EdgeInsets.only(bottom: 12.0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Theme(
              // This removes the tiny borders ExpansionTile adds by default
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                iconColor: AppColors.primaryGreen,
                collapsedIconColor: isDark ? Colors.white70 : Colors.grey,
                title: Text(
                  _faqs[index]['question']!,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 16.0),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _faqs[index]['answer']!,
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.grey[700],
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}