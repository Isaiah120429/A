import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'screens/splash_screen.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await GoogleFonts.pendingFonts([
    GoogleFonts.playfairDisplay(),
    GoogleFonts.montserrat(),
  ]);

  try {
    await Firebase.initializeApp(
      options: const FirebaseOptions(
        apiKey: "AIzaSyD__w5lh9b7zg7wUX2-hd4meRTGdBpzeqQ",
        authDomain: "worship-team-app-ac0eb.firebaseapp.com",
        projectId: "worship-team-app-ac0eb",
        storageBucket: "worship-team-app-ac0eb.firebasestorage.app",
        messagingSenderId: "616124787110",
        appId: "1:616124787110:web:67676882cda13aaf3d0767",
      ),
    );
    print("✅ Firebase initialized");
  } catch (e) {
    print("❌ Firebase init error: $e");
  }

  // ✅ Only initialize OneSignal on non-web platforms (Android/iOS)
  if (!kIsWeb) {
    OneSignal.initialize("6eed93c0-d444-4990-9c6d-cc151a557578");
    await OneSignal.Notifications.requestPermission(true);

    OneSignal.Notifications.addClickListener((event) {
      final data = event.notification.additionalData;
      if (data != null) {
        final type = data['type'];
        final id = data['id'];
        print("🔔 Notification tapped: type=$type, id=$id");
      }
    });
    print("✅ OneSignal initialized (mobile)");
  } else {
    print("⚠️ OneSignal not supported on web – skipping");
  }

  runApp(const WorshipTeamApp());
}

class WorshipTeamApp extends StatelessWidget {
  const WorshipTeamApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shachah',
      navigatorKey: navigatorKey,
      theme: ThemeData.dark().copyWith(
        primaryColor: const Color(0xFF6E3C19),
        scaffoldBackgroundColor: Colors.transparent,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6E3C19),
          brightness: Brightness.dark,
        ),
      ),
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// ✅ Sync function – only runs on non-web, no setExternalId
Future<void> syncOneSignalUser(String userId, String role) async {
  if (kIsWeb) {
    print("⚠️ syncOneSignalUser skipped (web)");
    return;
  }

  try {
    await Future.delayed(const Duration(seconds: 2));
    final onesignalId = await OneSignal.User.getOnesignalId();
    if (onesignalId != null && onesignalId.isNotEmpty) {
      await FirebaseFirestore.instance.collection('users').doc(userId).set({
        'onesignalId': onesignalId,
        'role': role,
      }, SetOptions(merge: true));
      print("✅ OneSignal ID stored: $onesignalId");
    } else {
      print("⚠️ OneSignal ID not available yet");
    }
    await OneSignal.User.addTags({"role": role});
    print("✅ Role tag added: $role");
  } catch (e) {
    print("❌ Sync error: $e");
  }
}