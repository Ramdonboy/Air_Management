import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/flight_model.dart';

class FlightService {
  final CollectionReference<Map<String, dynamic>> flights =
      FirebaseFirestore.instance.collection('flights');

  // ================= ➕ ADD FLIGHT =================
  Future<void> addFlight(FlightModel flight) async {
    try {
      await flights.add({
        ...flight.toMap(),
        "createdAt": FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception("Failed to add flight: $e");
    }
  }

  // ================= 📥 GET FLIGHTS =================
  Stream<List<FlightModel>> getFlights() {
    return flights
        .orderBy("createdAt", descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return FlightModel.fromMap(doc.id, data);
      }).toList();
    });
  }

  // ================= ✏️ UPDATE FLIGHT =================
  Future<void> updateFlight(String id, FlightModel flight) async {
    try {
      await flights.doc(id).update({
        ...flight.toMap(),
        "updatedAt": FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw Exception("Failed to update flight: $e");
    }
  }

  // ================= ❌ DELETE FLIGHT =================
  Future<void> deleteFlight(String id) async {
    try {
      await flights.doc(id).delete();
    } catch (e) {
      throw Exception("Failed to delete flight: $e");
    }
  }
}