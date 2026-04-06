import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';

import 'package:safesound/providers/auth_provider.dart';
import 'package:safesound/screens/auth/login_screen.dart';
import 'package:safesound/screens/auth/register_screen.dart';
import 'package:safesound/screens/auth/pairing_screen.dart';
import 'package:safesound/screens/guardian/guardian_dashboard.dart';
import 'package:safesound/screens/guardian/elder_profile_screen.dart';
import 'package:safesound/screens/guardian/alert_history_screen.dart';
import 'package:safesound/screens/guardian/settings_screen.dart';
import 'package:safesound/screens/safesound/elder_home_screen.dart';
import 'package:safesound/screens/safesound/contacts_screen.dart';
import 'package:safesound/services/notification_service.dart';
import 'package:safesound/utils/app_theme.dart';

/// Background message handler for FCM (must be top-level)
// @pragma('vm:entry-point')
// Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   await Firebase.initializeApp();
//   debugPrint('[SafeSound] Background message: ${message.messageId}');
// }

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp();

  // Set up background message handler
  // FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // Initialize notifications
  final notificationService = NotificationService();
  await notificationService.initialize();

  runApp(const SafeSoundApp());
}

class SafeSoundApp extends StatelessWidget {
  const SafeSoundApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..checkAuthState()),
      ],
      child: MaterialApp(
        title: 'SafeSound',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _AuthGate(),
        routes: {
          '/login': (_) => const LoginScreen(),
          '/register': (_) => const RegisterScreen(),
          '/pairing': (_) => const PairingScreen(),
          '/guardian/home': (_) => const GuardianDashboard(),
          '/guardian/elder-profile': (_) => const ElderProfileScreen(),
          '/guardian/alerts': (_) => AlertHistoryScreen(),
          '/guardian/settings': (_) => const SettingsScreen(),
          '/elder/home': (_) => const ElderHomeScreen(),
          '/elder/contacts': (_) => const ContactsScreen(),
        },
      ),
    );
  }
}

/// Auth gate — routes user based on login state and role
class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (auth.isLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        if (!auth.isLoggedIn) {
          return const LoginScreen();
        }

        // Route based on role
        if (auth.isGuardian) {
          return const GuardianDashboard();
        } else {
          return const ElderHomeScreen();
        }
      },
    );
  }
}
