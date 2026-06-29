import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking_model.dart';

class BookingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// ✅ SAVE BOOKING
  Future<void> createBooking(BookingModel booking) async {
    await _firestore.collection('bookings').add(booking.toMap());
  }

  /// ✅ GET BOOKINGS
/// ✅ GET BOOKINGS (Latest First)
Stream<List<BookingModel>> getUserBookings(String userId) {
  return _firestore
      .collection('bookings')
      .where('userId', isEqualTo: userId)
      .snapshots()
      .map((snapshot) {

    final bookings = snapshot.docs.map((doc) {
      return BookingModel.fromMap(doc.data());
    }).toList();

    bookings.sort((a, b) {
      final aTime = a.createdAt ?? Timestamp(0, 0);
      final bTime = b.createdAt ?? Timestamp(0, 0);
      return bTime.compareTo(aTime); // newest first
    });

    return bookings;
  });
}

  /// ✅ GET ALL BOOKINGS (Admin)
  Stream<List<BookingModel>> getAllBookings() {
    return _firestore
        .collection('bookings')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => BookingModel.fromMap(doc.data()))
            .toList());
  }
}
