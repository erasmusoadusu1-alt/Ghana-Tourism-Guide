import 'package:cloud_firestore/cloud_firestore.dart';
import '../firebase_place_datasource.dart';
import '../../models/place_model.dart';

class FirebasePlaceDatasourceImpl implements FirebasePlaceDatasource {
  final FirebaseFirestore _firestore;

  FirebasePlaceDatasourceImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _placesCollection =>
      _firestore.collection('places');

  PlaceModel _placeFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) {
      throw StateError('Missing place data for document ${doc.id}');
    }
    return PlaceModel.fromJson({...data, 'id': doc.id});
  }

  @override
  Future<List<PlaceModel>> getAllPlaces() async {
    final snapshot = await _placesCollection.get();
    return snapshot.docs.map(_placeFromDoc).toList();
  }

  @override
  Future<PlaceModel?> getPlaceById(String id) async {
    final doc = await _placesCollection.doc(id).get();
    if (!doc.exists) return null;
    return _placeFromDoc(doc);
  }

  @override
  Future<List<PlaceModel>> searchPlaces(String query) async {
    final normalizedQuery = query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) return [];

    final snapshot = await _placesCollection.get();
    return snapshot.docs
        .map(_placeFromDoc)
        .where((place) {
          final name = place.name.toLowerCase();
          final description = place.description.toLowerCase();
          final category = place.category.toLowerCase();
          return name.contains(normalizedQuery) ||
              description.contains(normalizedQuery) ||
              category.contains(normalizedQuery);
        })
        .toList();
  }

  @override
  Future<List<PlaceModel>> getPlacesByCategory(String category) async {
    final normalizedCategory = category.trim();
    if (normalizedCategory.isEmpty) return [];

    final snapshot = await _placesCollection
        .where('category', isEqualTo: normalizedCategory)
        .get();
    return snapshot.docs.map(_placeFromDoc).toList();
  }
}
