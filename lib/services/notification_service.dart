import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:music_swap/app.dart' show rootScaffoldMessengerKey;

class NotificationService {
  static final _messaging = FirebaseMessaging.instance;

  // Call once on app start
  static Future<void> initialize() async {
    // Request permission (browser prompt on web)
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional) {
      await _saveToken();
    }

    // Foreground message handler — shows in-app banner
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final title = message.notification?.title ?? 'MusicSwap';
      final body = message.notification?.body ?? '';
      debugPrint('🔔 Foreground message: $title');

      rootScaffoldMessengerKey.currentState?.showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 5),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          content: Row(
            children: [
              const Icon(Icons.notifications, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                    if (body.isNotEmpty)
                      Text(body, style: const TextStyle(color: Colors.white70, fontSize: 12)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  // Save FCM token to Firestore for this user
  static Future<void> _saveToken() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    try {
      // For web, pass the VAPID key
      String? token;
      if (kIsWeb) {
        token = await _messaging.getToken(
          vapidKey: 'BPT_rS5oOJhQ0zb8a5tBaQ0dX8Xw43jbDfEgL5PJTpkx8ZbEhhOjTJqV94M97Cxvi74lmm0UmTAuawShG6ep99U',
        );
      } else {
        token = await _messaging.getToken();
      }

      if (token == null) return;

      debugPrint('📱 FCM Token: $token');

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set({'fcmToken': token}, SetOptions(merge: true));
    } catch (e) {
      debugPrint('❌ Error saving FCM token: $e');
    }
  }

  // Called when user toggles Push Notifications OFF
  static Future<void> deleteToken() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    try {
      await _messaging.deleteToken();
      if (uid != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .set({'fcmToken': FieldValue.delete()}, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('❌ Error deleting FCM token: $e');
    }
  }

  // Called when user toggles Push Notifications ON
  static Future<void> enableToken() async {
    await _saveToken();
  }
}
