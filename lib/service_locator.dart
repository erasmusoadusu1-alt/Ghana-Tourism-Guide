import 'package:get_it/get_it.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;

// Domain - Repositories
import 'domain/repositories/place_repository.dart';
import 'domain/repositories/review_repository.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/repositories/user_repository.dart';

// Data - Datasources
import 'data/datasources/firebase_place_datasource.dart';
import 'data/datasources/firebase_review_datasource.dart';
import 'data/datasources/firebase_auth_datasource.dart';
import 'data/datasources/firebase_user_datasource.dart';
import 'data/datasources/local_place_cache.dart';

import 'data/datasources/impl/firebase_place_datasource_impl.dart';
import 'data/datasources/impl/firebase_review_datasource_impl.dart';
import 'data/datasources/impl/firebase_auth_datasource_impl.dart';
import 'data/datasources/impl/firebase_user_datasource_impl.dart';
import 'data/datasources/impl/local_place_cache_impl.dart';

// Data - Repositories
import 'data/repositories/review_repository_impl.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/repositories/user_repository_impl.dart';
// ADDED: Our new direct Firebase Repository
import 'data/repositories/firebase_place_repository.dart'; 

// Presentation - Providers
import 'presentation/providers/auth_provider.dart';

final getIt = GetIt.instance;

void setupServiceLocator() {
  // --- ADDED FOR OFFLINE SUPPORT ---
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
  );

  // Firebase instances
  getIt.registerSingleton<firebase_auth.FirebaseAuth>(
      firebase_auth.FirebaseAuth.instance);
  getIt.registerSingleton<FirebaseFirestore>(FirebaseFirestore.instance);

  // Data Sources
  getIt.registerSingleton<FirebaseAuthDatasource>(
    FirebaseAuthDatasourceImpl(),
  );

  getIt.registerSingleton<FirebaseReviewDatasource>(
    FirebaseReviewDatasourceImpl(firestore: getIt<FirebaseFirestore>()),
  );

  getIt.registerSingleton<FirebaseUserDatasource>(
    FirebaseUserDatasourceImpl(firestore: getIt<FirebaseFirestore>()),
  );

  getIt.registerSingleton<FirebasePlaceDatasource>(
    FirebasePlaceDatasourceImpl(),
  );

  getIt.registerSingleton<LocalPlaceCacheDatasource>(
    LocalPlaceCacheImpl(),
  );

  // Repositories
  getIt.registerSingleton<AuthRepository>(
    AuthRepositoryImpl(
      getIt<FirebaseAuthDatasource>(),
      getIt<FirebaseUserDatasource>(),
    ),
  );

  getIt.registerSingleton<ReviewRepository>(
    ReviewRepositoryImpl(
      getIt<FirebaseReviewDatasource>(),
      firestore: getIt<FirebaseFirestore>(),
    ),
  );

  // UPDATED: Swapped the old PlaceRepositoryImpl for our new FirebasePlaceRepository
  getIt.registerSingleton<PlaceRepository>(
    FirebasePlaceRepository(),
  );

  getIt.registerSingleton<UserRepository>(
    UserRepositoryImpl(
      getIt<FirebaseUserDatasource>(),
    ),
  );

  // Providers
  getIt.registerSingleton<AuthProvider>(
    AuthProvider(getIt<AuthRepository>()),
  );
}