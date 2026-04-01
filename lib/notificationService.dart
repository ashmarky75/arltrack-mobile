import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {

  final FirebaseMessaging _firebaseMessaging =
      FirebaseMessaging.instance;

  Future<void> init() async {

    // 🔥 request permission
    await _firebaseMessaging.requestPermission();

    // 🔥 get token (important for testing)
    String? token = await _firebaseMessaging.getToken();
    print("FCM TOKEN: $token");

    // 🔥 foreground message
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("Message received: ${message.notification?.title}");
    });
  }
}