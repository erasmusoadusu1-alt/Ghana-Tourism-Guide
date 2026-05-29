import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart'; 

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;

  Future<void> initialize() async {
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      String? token;
      
      // --- NEW: PLATFORM CHECK ---
      if (kIsWeb) {
        // If running on Chrome/Web, use the VAPID key
        token = await _fcm.getToken(
          vapidKey: "BD1rfhQkOmsH6WZoxbqvuF2HA6gqDNpIQOahSHA0x1VTEm9aB8b47vjvkPvqmIdRZ1HcSH3iM2MCvgUD-yQCo3U", 
        );
      } else {
        // If running on Android (Samsung A06), do it normally
        token = await _fcm.getToken();
      }
      
      debugPrint("Firebase Token: $token"); 
    }

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint("Foreground message received: ${message.notification?.title}");
    });
  }
}