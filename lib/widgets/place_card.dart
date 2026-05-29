import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../domain/entities/place.dart';
import '../presentation/screens/place_details_screen.dart'; // <-- FIXED PATH
import '../presentation/providers/review_provider.dart';    // <-- FIXED PATH

class PlaceCard extends StatelessWidget {
  final Place place;

  const PlaceCard({super.key, required this.place});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8.0),
      clipBehavior: Clip.antiAlias, 
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PlaceDetailsScreen(place: place),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- BULLETPROOF IMAGE SECTION ---
            SizedBox(
              height: 200,
              width: double.infinity,
              child: Image.network(
                place.imageUrl,
                fit: BoxFit.fill,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    color: Colors.grey[200],
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[200],
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.landscape, size: 50, color: Colors.grey[400]),
                        const SizedBox(height: 8),
                        Text(
                          'Image not available',
                          style: TextStyle(color: Colors.grey[500], fontSize: 12),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            
            // --- TEXT & INFO SECTION ---
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    place.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Color(0xFF1B5E20), size: 16),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          place.location,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    place.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // --- NEW: DYNAMIC FIREBASE STARS ---
                      FutureBuilder<List<dynamic>>(
                        // Future.wait lets us fetch the average AND the count simultaneously!
                        future: Future.wait([
                          context.read<ReviewProvider>().getAverageRating(place.id),
                          context.read<ReviewProvider>().getReviewCount(place.id),
                        ]),
                        builder: (context, snapshot) {
                          // Default to 0 while loading
                          double average = 0.0;
                          int count = 0;

                          if (snapshot.hasData) {
                            average = snapshot.data![0] as double;
                            count = snapshot.data![1] as int;
                          }

                          return Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 20),
                              const SizedBox(width: 4),
                              Text(
                                average.toStringAsFixed(1),
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              Text(
                                ' ($count)',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      // ------------------------------------
                      Chip(
                        label: Text(
                          place.category,
                          style: const TextStyle(fontSize: 10),
                        ),
                        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                        padding: EdgeInsets.zero,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}