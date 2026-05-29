import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/review.dart';
import '../providers/review_provider.dart';
import '../../theme/app_colors.dart';

class EditReviewDialog extends StatefulWidget {
  final Review review;

  const EditReviewDialog({super.key, required this.review});

  @override
  State<EditReviewDialog> createState() => _EditReviewDialogState();
}

class _EditReviewDialogState extends State<EditReviewDialog> {
  late double _rating;
  late TextEditingController _commentController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill the dialog with the user's existing review data!
    _rating = widget.review.rating;
    _commentController = TextEditingController(text: widget.review.comment);
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitEdit() async {
    if (_rating == 0 || _commentController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide a rating and a comment.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Create a new Review object with the exact same ID, but new text/rating
    final updatedReview = Review(
      id: widget.review.id,
      userId: widget.review.userId,
      userName: widget.review.userName,
      placeId: widget.review.placeId,
      rating: _rating,
      comment: _commentController.text.trim(),
      date: DateTime.now(), // Update the timestamp to show it was recently edited
      images: widget.review.images,
    );

    try {
      await context.read<ReviewProvider>().updateReview(updatedReview);
      
      if (mounted) {
        Navigator.of(context).pop(); // Close the dialog
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Review updated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Theme.of(context).cardColor,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Edit Review',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 20),
            
            // --- STAR RATING ---
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    index < _rating ? Icons.star : Icons.star_border,
                    color: Colors.amber,
                    size: 32,
                  ),
                  onPressed: () => setState(() => _rating = index + 1.0),
                );
              }),
            ),
            const SizedBox(height: 16),
            
            // --- TEXT FIELD ---
            TextField(
              controller: _commentController,
              maxLines: 4,
              style: TextStyle(color: isDark ? Colors.white : Colors.black87),
              decoration: InputDecoration(
                hintText: 'Update your experience...',
                hintStyle: TextStyle(color: isDark ? Colors.white54 : Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: isDark ? Colors.grey[700]! : Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: isDark ? Colors.grey[700]! : Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: isDark ? Colors.greenAccent : AppColors.primaryGreen),
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // --- BUTTONS ---
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Cancel', style: TextStyle(color: isDark ? Colors.white54 : Colors.grey)),
                ),
                const SizedBox(width: 8),
                _isLoading
                    ? const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 20),
                        child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)),
                      )
                    : ElevatedButton(
                        onPressed: _submitEdit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark ? Colors.green.shade700 : AppColors.primaryGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Update'),
                      ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}