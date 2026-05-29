import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:provider/provider.dart';
import 'service_locator.dart' as service_locator_module;

import 'theme/app_colors.dart'; 

// --- SERVICES ---
import 'services/notification_service.dart'; 

// --- SCREENS ---
import 'presentation/screens/home_screen.dart';
import 'presentation/screens/profile_screen.dart';
import 'presentation/screens/search_screen.dart';
import 'presentation/screens/map_screen.dart';
import 'presentation/screens/signin_screen.dart';
import 'presentation/screens/signup_screen.dart'; 
import 'presentation/screens/ai_assistant_screen.dart';
import 'presentation/screens/notifications_history_screen.dart'; 
import 'presentation/screens/help_faq_screen.dart'; 
import 'presentation/screens/contact_us_screen.dart'; 
import 'presentation/screens/about_screen.dart'; 

// --- PROVIDERS ---
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/place_provider.dart';
import 'presentation/providers/review_provider.dart';
import 'presentation/providers/user_provider.dart';
import 'presentation/providers/theme_provider.dart'; 
import 'presentation/providers/favorite_provider.dart'; 

// --- REPOSITORIES ---
import 'domain/repositories/place_repository.dart';
import 'domain/repositories/review_repository.dart';
import 'domain/repositories/user_repository.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Initialize notifications before the app boots
  await NotificationService().initialize();

  service_locator_module.setupServiceLocator();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) => service_locator_module.getIt<AuthProvider>()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()), 
        ChangeNotifierProvider(
          create: (_) => PlaceProvider(
              service_locator_module.getIt<PlaceRepository>()),
        ),
        ChangeNotifierProvider(
          create: (_) => ReviewProvider(
              service_locator_module.getIt<ReviewRepository>()),
        ),
        ChangeNotifierProvider(
          create: (_) => UserProvider(
              service_locator_module.getIt<UserRepository>()),
        ),
        ChangeNotifierProvider(
          create: (_) => FavoriteProvider(),
        ),
      ],
      child: const TourismGuideApp(),
    ),
  );
}

class TourismGuideApp extends StatelessWidget {
  const TourismGuideApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ghana Tourism Guide',
      theme: themeProvider.currentTheme, 
      home: const MainScreen(),
      routes: {
        '/profile': (context) => const ProfileScreen(),
        '/search': (context) => const SearchScreen(),
        '/map': (context) => const MapScreen(),
        '/signin': (context) => const SigninScreen(),
        '/signup': (context) => const SignupScreen(), 
        '/ai-assistant': (context) => const AIAssistantScreen(),
        '/notifications-history': (context) => const NotificationsHistoryScreen(),
        '/help-faq': (context) => const HelpFaqScreen(),
        '/contact-us': (context) => const ContactUsScreen(),
        // NEW: Registered the About route
        '/about': (context) => const AboutScreen(),
      },
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  static const List<Widget> _screens = [
    HomeScreen(),
    SearchScreen(),
    MapScreen(),
    ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.search), label: 'Search'),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Map'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: isDark ? Colors.greenAccent : AppColors.primaryGreen, 
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        backgroundColor: Theme.of(context).cardColor, 
      ),
    );
  }
}