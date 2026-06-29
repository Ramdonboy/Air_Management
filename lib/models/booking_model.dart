import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String userId;
  final String from;
  final String to;
  final String airline;
  final String date;
  final String time;
  final List<String> selectedSeats;
  final double totalAmount;
  final String status;
  final Timestamp? createdAt; // NEW

  BookingModel({
    required this.userId,
    required this.from,
    required this.to,
    required this.airline,
    required this.date,
    required this.time,
    required this.selectedSeats,
    required this.totalAmount,
    required this.status,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'from': from,
      'to': to,
      'airline': airline,
      'date': date,
      'time': time,
      'selectedSeats': selectedSeats,
      'totalAmount': totalAmount,
      'status': status,
      'createdAt': createdAt, // NEW
    };
  }

  factory BookingModel.fromMap(Map<String, dynamic> map) {
    return BookingModel(
      userId: map['userId'] ?? '',
      from: map['from'] ?? '',
      to: map['to'] ?? '',
      airline: map['airline'] ?? '',
      date: map['date'] ?? '',
      time: map['time'] ?? '',
      selectedSeats: (map['selectedSeats'] as List)
          .map((seat) => seat.toString())
          .toList(),
      totalAmount: (map['totalAmount'] as num).toDouble(),
      status: map['status'] ?? 'Confirmed',
      createdAt: map['createdAt'] as Timestamp?,
    );
  }
}
