import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'firebase_options.dart';

// Screens
import 'features/auth/login_screen.dart';
import 'features/admin/admin_dashboard.dart';
import 'features/users/home_screen.dart';
import 'features/auth/landing_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  /// ✅ STATUS BAR
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  await createDefaultAdmin();

  runApp(const MyApp());
}

/// ✅ CREATE ADMIN (SAFE)
Future<void> createDefaultAdmin() async {
  final auth = FirebaseAuth.instance;
  final db = FirebaseFirestore.instance;

  const email = "admin@gmail.com";
  const password = "123456";

  try {
    final userCred = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await db.collection("users").doc(userCred.user!.uid).set({
      "name": "Admin",
      "email": email,
      "phone": "0000000000",
      "role": "admin",
    });

    await auth.signOut();

    print("✅ Admin Created");
  } on FirebaseAuthException catch (e) {
    if (e.code == 'email-already-in-use') {
      print("ℹ️ Admin already exists");
    } else {
      print("❌ Auth Error: ${e.message}");
    }
  } catch (e) {
    print("❌ Error: $e");
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  /// 🔍 GET USER ROLE
  Future<String?> getUserRole(String uid) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .get();

      return doc.data()?['role'];
    } catch (e) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Air Management System',

      /// 🔥 PREMIUM DARK THEME (NO WHITE SHADE ANYWHERE)
      theme: ThemeData(
        useMaterial3: true,

        brightness: Brightness.dark,

        /// ✅ BACKGROUND FIX
        scaffoldBackgroundColor: const Color(0xFF0D0D0D),
        canvasColor: const Color(0xFF0D0D0D),

        /// ✅ REMOVE WHITE OVERLAY COMPLETELY
        colorScheme: const ColorScheme.dark(
          surface: Color(0xFF0D0D0D),
        ),

        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,

        /// ✅ APPBAR FIX (IMPORTANT)
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0D0D0D),
          elevation: 0,
          surfaceTintColor: Colors.transparent, // 💥 removes white layer
        ),
      ),

home: StreamBuilder<User?>(
  stream: FirebaseAuth.instance.authStateChanges(),
  builder: (context, snapshot) {

    if (snapshot.connectionState ==
        ConnectionState.waiting) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    /// FIRST SCREEN
    if (!snapshot.hasData) {
      return const LandingScreen();
    }

    final user = snapshot.data!;

    return FutureBuilder<String?>(
      future: getUserRole(user.uid),
      builder: (context, roleSnapshot) {

        if (roleSnapshot.connectionState ==
            ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final role = roleSnapshot.data;

        if (role == "admin") {
          return const AdminDashboard();
        }

        return UserHomeScreen(
          username:
              user.email?.split('@')[0] ?? "User",
        );
      },
    );
  },
),
    );
  }
}