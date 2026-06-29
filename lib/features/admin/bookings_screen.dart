import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BookingsScreen extends StatelessWidget {
  const BookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111827),

      appBar: AppBar(
        backgroundColor: const Color(0xFF111827),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Bookings",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('bookings')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, bookingSnapshot) {
          if (bookingSnapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (bookingSnapshot.hasError) {
            return Center(
              child: Text(
                bookingSnapshot.error.toString(),
                style: const TextStyle(
                  color: Colors.white,
                ),
              ),
            );
          }

          if (!bookingSnapshot.hasData ||
              bookingSnapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No Bookings Found",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                ),
              ),
            );
          }

          final bookings = bookingSnapshot.data!.docs;

          return FutureBuilder<List<Map<String, dynamic>>>(
            future: _loadBookingData(bookings),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              final rows = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                  headingRowColor:
                      WidgetStateProperty.all(
                    Colors.blueGrey.shade900,
                  ),

                  dataRowColor:
                      WidgetStateProperty.all(
                    Colors.white.withValues(alpha: 0.05),
                  ),

                  border: TableBorder.all(
                    color: Colors.white24,
                  ),

                  columns: const [
                    DataColumn(
                      label: Text(
                        "User Name",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    DataColumn(
                      label: Text(
                        "Email",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    DataColumn(
                      label: Text(
                        "Airline",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    DataColumn(
                      label: Text(
                        "Route",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
              DataColumn(
                label: Text(
                  "Date",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              DataColumn(
                label: Text(
                  "Time",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

                    DataColumn(
                      label: Text(
                        "Seats",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    DataColumn(
                      label: Text(
                        "Amount",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],

                  rows: rows.map((row) {
                    return DataRow(
                      cells: [
                        DataCell(
                          Text(
                            row['name'],
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                        ),

                        DataCell(
                          Text(
                            row['email'],
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                        ),

                        DataCell(
                          Text(
                            row['airline'],
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                        ),

                        DataCell(
                          Text(
                            "${row['from']} → ${row['to']}",
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                        ),

                        DataCell(
                          Text(
                            row['date'],
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                        ),

                        DataCell(
                          Text(
                            row['time'],
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                        ),

DataCell(
  Text(
    row['seats'],
    style: const TextStyle(
      color: Colors.white,
    ),
  ),
),


                        DataCell(
                          Text(
                            "₹${row['amount']}",
                            style: const TextStyle(
                              color: Colors.greenAccent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
            ),
              );
            },
          );
        },
      
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _loadBookingData(
      List<QueryDocumentSnapshot> bookings) async {
    List<Map<String, dynamic>> data = [];

    for (var doc in bookings) {
      final booking =
          doc.data() as Map<String, dynamic>;

      final userId = booking['userId'];

      String name = "Unknown";
      String email = "No Email";

      try {
        final userDoc = await FirebaseFirestore
            .instance
            .collection('users')
            .doc(userId)
            .get();

        if (userDoc.exists) {
          final userData =
              userDoc.data() as Map<String, dynamic>;

          name = userData['name'] ?? "Unknown";
          email = userData['email'] ?? "No Email";
        }
      } catch (_) {}

      data.add({
        'name': name,
        'email': email,
        'airline':
            booking['airline'] ?? '',
        'from':
            booking['from'] ?? '',
        'to':
            booking['to'] ?? '',
        'date':
            booking['date'] ?? '',
        'time':
            booking['time'] ?? '',
'seats':
    (booking['selectedSeats'] ?? []).join(", "),
        'amount':
            booking['totalAmount'] ?? 0,
      });
    }

    return data;
  }
}