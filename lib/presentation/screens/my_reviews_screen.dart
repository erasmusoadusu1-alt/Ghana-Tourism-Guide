import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_colors.dart';
import '../providers/review_provider.dart';
import '../widgets/review_card.dart';
import '../widgets/edit_review_dialog.dart';

class MyReviewsScreen extends StatelessWidget {
  const MyReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final myReviews = context.watch<ReviewProvider>().reviews; 

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Your Reviews', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: isDark ? Colors.black : AppColors.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: myReviews.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.rate_review_outlined, 
                    size: 80, 
                    color: isDark ? Colors.grey[700] : Colors.grey[400]
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No reviews yet!',
                    style: TextStyle(
                      fontSize: 20, 
                      fontWeight: FontWeight.bold, 
                      color: isDark ? Colors.white : Colors.black87
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Share your experiences to help other\ntravelers discover the best spots.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: Colors.grey[500]),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                // --- HELPFUL UX HINT ---
                Padding(
                  padding: const EdgeInsets.only(top: 16.0, bottom: 4.0),
                  child: Text(
                    'Tap a review to edit, swipe left to delete.',
                    style: TextStyle(
                      color: isDark ? Colors.white54 : Colors.grey[600], 
                      fontSize: 13, 
                      fontStyle: FontStyle.italic
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: myReviews.length,
                    itemBuilder: (context, index) {
                      final review = myReviews[index];
                      
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: Dismissible(
                          key: Key(review.id), // Needs a unique ID to know which one to delete
                          direction: DismissDirection.endToStart, // Swipe right-to-left
                          
                          // The red background hidden behind the card
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            decoration: BoxDecoration(
                              color: Colors.red.shade400,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(Icons.delete_outline, color: Colors.white, size: 30),
                          ),
                          
                          // The confirmation popup so they don't delete by accident
                          confirmDismiss: (direction) async {
                            return await showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return AlertDialog(
                                  backgroundColor: Theme.of(context).cardColor,
                                  title: Text('Delete Review', style: TextStyle(color: isDark ? Colors.white : Colors.black)),
                                  content: Text('Are you sure you want to permanently delete this review?', style: TextStyle(color: isDark ? Colors.white70 : Colors.black87)),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.of(context).pop(false),
                                      child: Text('CANCEL', style: TextStyle(color: isDark ? Colors.white54 : Colors.grey)),
                                    ),
                                    TextButton(
                                      onPressed: () => Navigator.of(context).pop(true),
                                      child: const Text('DELETE', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                          
                          // The action triggered when they press "DELETE"
                          onDismissed: (direction) {
                            // Tell the provider to delete it
                            context.read<ReviewProvider>().deleteReview(review.id);
                            
                            // Show a quick success message
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Review deleted successfully'),
                                backgroundColor: isDark ? Colors.grey[800] : Colors.black87,
                              ),
                            );
                          },
                          // --- UPDATED: WRAPPED IN INKWELL TO TRIGGER EDIT DIALOG ---
                          child: InkWell(
                            borderRadius: BorderRadius.circular(16),
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (context) => EditReviewDialog(review: review),
                              );
                            },
                            child: ReviewCard(review: review),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}