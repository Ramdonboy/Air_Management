import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/notification_service.dart';
class BookingScreen extends StatefulWidget {
  final String flightId;
  final String airline;
  final String from;
  final String to;
  final String date;
  final String time;
  final int price;
  final int availableSeats;

  const BookingScreen({
    super.key,
    required this.flightId,
    required this.airline,
    required this.from,
    required this.to,
    required this.date,
    required this.time,
    required this.price,
    required this.availableSeats,
  });

  @override
  State<BookingScreen> createState() =>
      _BookingScreenState();
}

class _BookingScreenState
    extends State<BookingScreen> {
  final NotificationService notificationService =
      NotificationService();
     void showSuccessDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.check_circle,
              color: Colors.green, size: 80),
          SizedBox(height: 10),
          Text(
            "Ticket Booked!",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6),
          Text("Your flight has been confirmed"),
        ],
      ),
    ),
  );

  /// AUTO CLOSE + NAVIGATE
Future.delayed(const Duration(seconds: 2), () {
  if (!mounted) return;
  Navigator.pop(context);
  Navigator.pushReplacementNamed(context, '/my-trips');
});
} 
      List<int> currentBookedSeats = [];
  List<int> selectedSeats = [];
  List<int> bookedSeats = [];

  bool isLoading = false;
Widget _infoChip(
  IconData icon,
  String text,
) {
  return Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 8,
    ),
    decoration: BoxDecoration(
      color: Colors.white24,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: Colors.white,
          size: 16,
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}
  @override
  void initState() {
    super.initState();
    loadBookedSeats();
  }

  Future<void> loadBookedSeats() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('flights')
          .doc(widget.flightId)
          .get();

      if (doc.exists) {
        final data = doc.data()!;

        final seats =
            (data['bookedSeats'] ?? [])
                .map<int>((e) => e as int)
                .toList();

        setState(() {
          bookedSeats = seats;
        });
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

Future<void> confirmBooking() async {
  if (selectedSeats.isEmpty) return;

  setState(() {
    isLoading = true;
  });

  try {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception("User not logged in");
    }

    final totalAmount = selectedSeats.length * widget.price;

    /// GET CURRENT FLIGHT DATA
    final flightDoc = await FirebaseFirestore.instance
        .collection('flights')
        .doc(widget.flightId)
        .get();

    final flightData = flightDoc.data()!;

    currentBookedSeats =
        List<int>.from(flightData['bookedSeats'] ?? []);

    /// ADD NEW SEATS
currentBookedSeats = [
  ...currentBookedSeats,
  ...selectedSeats,
].toSet().toList();

    /// UPDATE FLIGHT
    await FirebaseFirestore.instance
        .collection('flights')
        .doc(widget.flightId)
        .update({
      'bookedSeats': currentBookedSeats,
      'seats': widget.availableSeats - selectedSeats.length,
    });

    /// SAVE BOOKING
/// ✅ SAVE BOOKING (already present)
await FirebaseFirestore.instance
    .collection('bookings')
    .add({
  'flightId': widget.flightId,
  'airline': widget.airline,
  'from': widget.from,
  'to': widget.to,
  'date': widget.date,
  'time': widget.time,
  'selectedSeats': selectedSeats.map((e) => "S$e").toList(),
  'seatCount': selectedSeats.length,
  'price': widget.price,
  'totalAmount': totalAmount,
  'userId': user.uid,
  'userEmail': user.email,
  'status': 'Confirmed',
  'createdAt': Timestamp.now(),
});


/// 🔔 ✅ ADD NOTIFICATION
await notificationService.addNotification(
  userId: user.uid,
  title: "Booking Confirmed ✈️",
  message: "Your flight ticket has been booked successfully.",
  airline: widget.airline,
  from: widget.from,
  to: widget.to,
  date: widget.date,
  time: widget.time,
);

/// 🔥 SHOW SNACKBAR
ScaffoldMessenger.of(context).showSnackBar(
  const SnackBar(
    content: Text(
        "Booking Successful! Check My Trips for your ticket."),
  ),
);

showSuccessDialog(context);

    /// ✅ CLEAR SELECTION (NEW)
    setState(() {
      selectedSeats.clear();
    });

    /// ✅ RELOAD SEATS (NEW)
    await loadBookedSeats();

    if (!mounted) return;



  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.toString())),
    );
  }

  setState(() {
    isLoading = false;
  });
}

  @override
  Widget build(BuildContext context) {
    final totalAmount =
        selectedSeats.length * widget.price;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F2FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F2FA),
        elevation: 0,
        iconTheme:
            const IconThemeData(color: Colors.black),
        title: const Text(
          "Seat Selection",
          style: TextStyle(color: Colors.black),
        ),
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Container(
            constraints:
                const BoxConstraints(maxWidth: 900),
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                /// FLIGHT CARD
                Container(
  padding: const EdgeInsets.all(24),
  decoration: BoxDecoration(
    gradient: const LinearGradient(
      colors: [
        Color(0xFF2563EB),
        Color(0xFF1E40AF),
      ],
    ),
    borderRadius: BorderRadius.circular(24),
    boxShadow: const [
      BoxShadow(
        color: Color(0x332563EB),
        blurRadius: 25,
        offset: Offset(0, 10),
      )
    ],
  ),
  child: Column(
    children: [

      Text(
        widget.airline,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
      ),

      const SizedBox(height: 20),

      Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
        children: [

          Column(
            children: [
              Text(
                widget.from.split('-').first.trim(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                "FROM",
                style: TextStyle(
                  color: Colors.white70,
                ),
              ),
            ],
          ),

Column(
  children: const [
    Icon(
      Icons.flight_takeoff,
      color: Colors.white,
      size: 35,
    ),

    SizedBox(height: 10),

    Text(
      "2h 45m",
      style: TextStyle(
        color: Colors.white70,
        fontSize: 14,
      ),
    ),
  ],
),

          Column(
            children: [
              Text(
                widget.to.split('-').first.trim(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                "TO",
                style: TextStyle(
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ],
      ),

      const SizedBox(height: 20),

      Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceEvenly,
        children: [

          _infoChip(
            Icons.calendar_today,
            widget.date,
          ),

          _infoChip(
            Icons.access_time,
            widget.time,
          ),
        ],
      ),
    ],
  ),
),

                const SizedBox(height: 30),

            const Text(
              "Select Seats",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),

                const SizedBox(height: 20),
Container(
  padding: const EdgeInsets.all(16),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
  ),
  child: Row(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: const [

      Row(
        children: [
          CircleAvatar(
            radius: 8,
            backgroundColor: Colors.grey,
          ),
          SizedBox(width: 6),
          Text("Available"),
        ],
      ),

      Row(
        children: [
          CircleAvatar(
            radius: 8,
            backgroundColor: Colors.green,
          ),
          SizedBox(width: 6),
          Text("Selected"),
        ],
      ),

      Row(
        children: [
          CircleAvatar(
            radius: 8,
            backgroundColor: Colors.red,
          ),
          SizedBox(width: 6),
          Text("Booked"),
        ],
      ),
    ],
  ),
),
                /// SEAT GRID
                GridView.builder(
                  shrinkWrap: true,
                  physics:
                      const NeverScrollableScrollPhysics(),
                 itemCount: 80,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 8,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                    childAspectRatio: 1,
                  ),
                  itemBuilder: (context, index) {
                    final seatNo = index + 1;

                    final isBooked =
                        bookedSeats.contains(
                            seatNo);

                    final isSelected =
                        selectedSeats.contains(
                            seatNo);

                    return InkWell(
                      onTap: isBooked
                          ? null
                          : () {
                              setState(() {
                                if (isSelected) {
                                  selectedSeats
                                      .remove(
                                          seatNo);
                                } else {
                                  selectedSeats
                                      .add(
                                          seatNo);
                                }
                              });
                            },
                      child: Container(
                        decoration: BoxDecoration(
gradient: LinearGradient(
  colors: isBooked
      ? [
          Colors.red.shade400,
          Colors.red.shade700,
        ]
      : isSelected
          ? [
              Colors.green.shade400,
              Colors.green.shade700,
            ]
          : [
              Colors.white,
              const Color(0xFFF1F5F9),
            ],
),
boxShadow: [
  BoxShadow(
    color: Colors.black.withOpacity(0.08),
    blurRadius: 8,
  ),
],
                          borderRadius:
                              BorderRadius
                                  .circular(
                                      10),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisAlignment:
                                MainAxisAlignment
                                    .center,
                            children: [
                              Icon(
                                Icons.event_seat,
                                color: isBooked ||
                                        isSelected
                                    ? Colors.white
                                    : Colors.black,
                              ),
                              const SizedBox(
                                  height: 4),
                              Text(
                                isBooked
                                    ? "Booked"
                                    : "$seatNo",
                                style:
                                    TextStyle(
                                  fontSize: 11,
                                  fontWeight:
                                      FontWeight
                                          .bold,
                                  color: isBooked ||
                                          isSelected
                                      ? Colors
                                          .white
                                      : Colors
                                          .black,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 30),

                /// SUMMARY
               Container(
  width: 350,
  padding: const EdgeInsets.all(24),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(24),
    boxShadow: const [
      BoxShadow(
        blurRadius: 20,
        color: Color(0x11000000),
      )
    ],
  ),
  child: Column(
    children: [

      Text(
        "${selectedSeats.length} Seats Selected",
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),

      const SizedBox(height: 12),

      Text(
        "₹$totalAmount",
        style: const TextStyle(
          fontSize: 36,
          fontWeight: FontWeight.bold,
          color: Color(0xFF059669),
        ),
      ),
    ],
  ),
),

                const SizedBox(height: 30),

SizedBox(
  width: double.infinity,
  height: 60,
  child: ElevatedButton.icon(
    icon: const Icon(
      Icons.flight_takeoff,
      color: Colors.white,
    ),
    label: const Text(
      "Confirm Booking",
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    ),
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF2563EB),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
    ),
    onPressed: (isLoading || selectedSeats.isEmpty)
        ? null
        : confirmBooking,
  ),
),
              ],
            ),
          ),
        ),
      ),
    );
  }
}