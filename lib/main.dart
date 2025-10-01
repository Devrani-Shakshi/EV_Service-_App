import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'Login/login_screen.dart';
import 'Login/register_screen.dart';
import 'Login/forgot_password_screen.dart';
import 'Login/privacy_policy_screen.dart';
import 'about_app_screen.dart';
import 'feedback_screen.dart';
import 'profile_screen.dart';
import 'screens/shopkeeper/shopkeeper_home_screen.dart';
import 'screens/service_provider/service_provider_home.dart';
import 'screens/User/User_Home.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vehicle Service App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const AuthWrapper(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/forgot': (context) => const ForgotPasswordScreen(),
        '/privacy': (context) => const PrivacyPolicyScreen(),
        '/shopkeeper-home': (context) => const ShopkeeperApp(),
        '/service-provider-home': (context) => const ServiceProviderApp(),
        '/customer-home': (context) => const UserApp(),
        '/profile': (context) => const ProfileScreen(),
        '/feedback': (context) => const FeedbackScreen(),
        '/about': (context) => const AboutAppScreen(),
      },
      onUnknownRoute: (settings) {
        // Fallback page if route not found
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text("Page not found")),
            body: Center(child: Text('Page "${settings.name}" not found')),
          ),
        );
      },
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (authSnapshot.hasData) {
          final user = authSnapshot.data!;
          return FutureBuilder<DocumentSnapshot>(
            future: FirebaseFirestore.instance
                .collection('customers')
                .doc(user.uid)
                .get(),
            builder: (context, roleSnapshot) {
              if (roleSnapshot.connectionState == ConnectionState.waiting) {
                return const Scaffold(
                  body: Center(child: CircularProgressIndicator()),
                );
              }

              if (roleSnapshot.hasData && roleSnapshot.data!.exists) {
                final data = roleSnapshot.data!.data() as Map<String, dynamic>;
                final role = data['role'];
                if (role == 'shopkeeper') return const ShopkeeperApp();
                if (role == 'service_provider')
                  return const ServiceProviderApp();
                if (role == 'customer') return const UserApp();
              }
              return const LoginScreen();
            },
          );
        }

        return const LoginScreen();
      },
    );
  }
}
