import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'booking_screen.dart';

class FlightListScreen extends StatelessWidget {
  const FlightListScreen({super.key});
Widget _detailItem(
  IconData icon,
  String text,
) {
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(
        icon,
        color: const Color(0xFF2563EB),
        size: 20,
      ),
      const SizedBox(height: 6),
      Text(
        text,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Color(0xFF475569),
        ),
      ),
    ],
  );
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
     backgroundColor: const Color.fromARGB(255, 172, 179, 188),
        appBar: AppBar(
          backgroundColor: const Color.fromARGB(255, 254, 254, 254),
          elevation: 0,
          centerTitle: true,
          iconTheme: const IconThemeData(
            color: Color(0xFF0F172A),
          ),
          title: const Text(
            "Available Flights",
            style: TextStyle(
              color: Color(0xFF0F172A),
              fontWeight: FontWeight.bold,
              fontSize: 26,
            ),
          ),
        ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('flights')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                "Error: ${snapshot.error}",
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 16,
                ),
              ),
            );
          }

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (!snapshot.hasData ||
              snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No Flights Available",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          }

          final flights = snapshot.data!.docs;

          return LayoutBuilder(
            builder: (context, constraints) {
              int crossAxisCount = 1;

              if (constraints.maxWidth >= 1200) {
                crossAxisCount = 3;
              } else if (constraints.maxWidth >= 700) {
                crossAxisCount = 2;
              } else {
                crossAxisCount = 1;
              }

              return GridView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: flights.length,
                gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  childAspectRatio: 1.35,
                ),
                itemBuilder: (context, index) {
                  final flight = flights[index];

                  final data =
                      flight.data() as Map<String, dynamic>;

                  final airline =
                      data['airline']?.toString() ??
                          'Unknown Airline';

                  final from =
                      data['from']?.toString() ?? '';

                  final to =
                      data['to']?.toString() ?? '';

                  final date =
                      data['date']?.toString() ?? '';

                  final time =
                      data['time']?.toString() ?? '';

                  final seats =
                      int.tryParse(
                            data['seats'].toString(),
                          ) ??
                          0;

                  final price =
                      int.tryParse(
                            data['price'].toString(),
                          ) ??
                          0;

                  return Container(
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0x14000000),
                          blurRadius: 25,
                          offset: Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        /// AIRLINE
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  const Text(
                                    "FROM",
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    from,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.flight,
                                color: Color(0xFF2563EB),
                              ),
                            ),

                            Expanded(
                              child: Column(
                                children: [
                                  const Text(
                                    "TO",
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    to,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 15),

                      Row(
  children: [
    Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(
        Icons.flight_takeoff,
        color: Color(0xFF2563EB),
      ),
    ),
    const SizedBox(width: 12),
    Expanded(
      child: Text(
        airline,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Color(0xFF0F172A),
        ),
      ),
    ),
  ],
),

const SizedBox(height: 10),


                        

                        /// DETAILS
                       Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _detailItem(
                                Icons.calendar_today_rounded,
                                date,
                              ),

                              Container(
                                height: 35,
                                width: 1,
                                color: Colors.grey.shade300,
                              ),

                              _detailItem(
                                Icons.access_time_rounded,
                                time,
                              ),

                              Container(
                                height: 35,
                                width: 1,
                                color: Colors.grey.shade300,
                              ),

                              _detailItem(
                                Icons.event_seat_rounded,
                                "$seats Seats",
                              ),
                            ],
                          ),
                        ),

                        const Spacer(),

                        /// PRICE + BUTTON
                        Row(
                          children: [
                            Expanded(
                              child:Text(
                              "₹$price",
                              style: const TextStyle(
                                color: Color(0xFF059669),
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            ),
                            SizedBox(
                              width: 110,
                              height: 48,
                              child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2563EB),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          BookingScreen(
                                        flightId:
                                            flight.id,
                                        airline:
                                            airline,
                                        from: from,
                                        to: to,
                                        date: date,
                                        time: time,
                                        price:
                                            price,
                                        availableSeats:
                                            seats,
                                      ),
                                    ),
                                  );
                                },
                                child: const Text(
                                  "Book",
                                  style: TextStyle(
                                    color:
                                        Colors.white,
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}