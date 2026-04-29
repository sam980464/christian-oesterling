import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/di/service_locator.dart';
import 'domain/repositories/i_auth_repository.dart';
import 'firebase_options.dart';
import 'services/in_app_chat_notification_service.dart';
import 'services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } else {
    await Firebase.initializeApp();
  }

  // Register all dependencies
  setupServiceLocator();

  // Push notifications
  await NotificationService.initialize();

  // Start/stop in-app chat notification listener on auth changes.
  // Uses userChanges() so the full profile (displayName) is available,
  // even on web where a cached session may not have it immediately.
  FirebaseAuth.instance.userChanges().listen((user) async {
    if (user != null) {
      String? username = user.displayName;
      if (username == null || username.isEmpty) {
        // Fallback: read username from Firestore (handles cached sessions)
        username = await sl<IAuthRepository>().getUsername();
      }
      if (username.isNotEmpty && username != 'Guest') {
        InAppChatNotificationService.startListening(username);
      }
    } else {
      InAppChatNotificationService.stopListening();
    }
  });

  // Sync Firebase Auth email → Firestore after email verification
  FirebaseAuth.instance.userChanges().listen((user) async {
    if (user == null || user.email == null) return;
    final repo = sl<IAuthRepository>();
    final username = await repo.getUsername();
    if (username.isNotEmpty) {
      await repo.updateEmailAcrossFirestore(user.uid, user.email!);
    }
  });

  runApp(const ProviderScope(child: MusicMarketApp()));
}
