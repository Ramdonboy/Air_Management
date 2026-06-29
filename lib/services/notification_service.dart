import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationService {
  Future<void> addNotification({
    required String userId,
    required String title,
    required String message,

    // Flight details
    String? airline,
    String? from,
    String? to,
    String? date,
    String? time,
  }) async {
    await FirebaseFirestore.instance
        .collection('notifications')
        .add({
      'userId': userId,
      'title': title,
      'message': message,

      'airline': airline,
      'from': from,
      'to': to,
      'date': date,
      'time': time,

      'createdAt': Timestamp.now(),
      'isRead': false,
    });
  }

  Stream<QuerySnapshot> getNotifications(
    String userId,
  ) {
    return FirebaseFirestore.instance
        .collection('notifications')
        .where(
          'userId',
          isEqualTo: userId,
        )
        .orderBy(
          'createdAt',
          descending: true,
        )
        .snapshots();
  }
}