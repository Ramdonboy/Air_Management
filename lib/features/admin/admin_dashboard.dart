import 'dart:ui';
import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../auth/login_screen.dart';
import 'add_flight_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Screens
import 'available_flights_screen.dart';
import 'bookings_screen.dart';
import 'users_screen.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  void logout(BuildContext context) async {
    await AuthService().logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  // ================= CARD =================
  Widget buildCard(
      String title, String value, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.white.withValues(alpha: 0.15),
                  Colors.white.withValues(alpha: 0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white24),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 15),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 14)),
                    const SizedBox(height: 5),
                    Text(value,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold)),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,

      // ❌ REMOVED FLOATING BUTTON

      appBar: AppBar(
        title: const Text("Admin Dashboard"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => logout(context),
          )
        ],
      ),

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ================= HEADER =================
                const Text(
                  "Welcome Admin 👋",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                const Text(
                  "Manage flights, bookings & users",
                  style: TextStyle(color: Colors.white70),
                ),

                const SizedBox(height: 25),

                // ================= FLIGHTS =================
                StreamBuilder(
                  stream: FirebaseFirestore.instance
                      .collection('flights')
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return buildCard("Flights", "...", Icons.flight, () {});
                    }

                    int count = snapshot.data!.docs.length;

                    return buildCard(
                      "Flights",
                      count.toString(),
                      Icons.flight,
                      () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AvailableFlightsScreen()),
                        );
                      },
                    );
                  },
                ),

                const SizedBox(height: 15),

                // ================= BOOKINGS =================
                StreamBuilder(
                  stream: FirebaseFirestore.instance
                      .collection('bookings')
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return buildCard(
                          "Bookings", "...", Icons.book_online, () {});
                    }

                    int count = snapshot.data!.docs.length;

                    return buildCard(
                      "Bookings",
                      count.toString(),
                      Icons.book_online,
                      () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const BookingsScreen()),
                        );
                      },
                    );
                  },
                ),

                const SizedBox(height: 15),

                // ================= USERS =================
                StreamBuilder(
                  stream: FirebaseFirestore.instance
                      .collection('users')
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return buildCard("Users", "...", Icons.people, () {});
                    }

                    int count = snapshot.data!.docs.length;

                    return buildCard(
                      "Users",
                      count.toString(),
                      Icons.people,
                      () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const UsersScreen()),
                        );
                      },
                    );
                  },
                ),

                const SizedBox(height: 15),

                // ================= ADD FLIGHT CARD (NEW) =================
                buildCard(
                  "Add Flight",
                  "Create new flight",
                  Icons.add_circle,
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => AddFlightScreen()),
                    );
                  },
                ),

                const SizedBox(height: 20),

                // ================= SYSTEM STATUS =================
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text("System Status",
                          style: TextStyle(color: Colors.white)),
                      Row(
                        children: [
                          Icon(Icons.circle, color: Colors.green, size: 10),
                          SizedBox(width: 5),
                          Text("Active",
                              style: TextStyle(color: Colors.white70)),
                        ],
                      )
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}