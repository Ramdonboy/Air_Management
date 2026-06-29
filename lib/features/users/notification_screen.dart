import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationScreen extends StatelessWidget {
const NotificationScreen({super.key});

@override
Widget build(BuildContext context) {
final user = FirebaseAuth.instance.currentUser;


return Scaffold(
  backgroundColor: const Color(0xFF111827),

  appBar: AppBar(
    backgroundColor: const Color(0xFF111827),
    elevation: 0,
    centerTitle: true,
    iconTheme: const IconThemeData(
      color: Colors.white,
    ),
    title: const Text(
      "Notifications",
      style: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    ),
  ),

  body: user == null
      ? const Center(
          child: Text(
            "Please login first",
            style: TextStyle(
              color: Colors.white,
            ),
          ),
        )
      : StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('notifications')
              .where(
                'userId',
                isEqualTo: user.uid,
              )
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Text(
                  snapshot.error.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                  ),
                ),
              );
            }

            if (!snapshot.hasData ||
                snapshot.data!.docs.isEmpty) {
              return const Center(
                child: Text(
                  "No Notifications",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 18,
                  ),
                ),
              );
            }

            final docs = snapshot.data!.docs;

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final data = docs[index].data()
                    as Map<String, dynamic>;

                return Container(
                  margin:
                      const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color:
                        Colors.white.withValues(alpha: 0.08),
                    borderRadius:
                        BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.white24,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [

                      Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor:
                                Colors.blue,
                            child: Icon(
                              Icons.notifications,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 12),

                          Expanded(
                            child: Text(
                              data['title'] ?? '',
                              style:
                                  const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Text(
                        data['message'] ?? '',
                        style: const TextStyle(
                          color: Colors.white70,
                        ),
                      ),

                      const SizedBox(height: 15),

                      const Divider(
                        color: Colors.white24,
                      ),

                      const SizedBox(height: 10),

                      Row(
                        children: [
                          const Icon(
                            Icons.flight_takeoff,
                            color: Colors.blue,
                          ),
                          const SizedBox(width: 10),

                          Expanded(
                            child: Text(
                              "${data['from'] ?? 'N/A'} → ${data['to'] ?? 'N/A'}",
                              style:
                                  const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight:
                                    FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          const Icon(
                            Icons.flight,
                            color: Colors.orange,
                            size: 18,
                          ),
                          const SizedBox(width: 10),

                          Text(
                            data['airline'] ?? 'N/A',
                            style:
                                const TextStyle(
                              color:
                                  Colors.white70,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today,
                            color: Colors.green,
                            size: 18,
                          ),
                          const SizedBox(width: 10),

                          Text(
                            "${data['date'] ?? 'N/A'} • ${data['time'] ?? 'N/A'}",
                            style:
                                const TextStyle(
                              color:
                                  Colors.white70,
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
        ),
);
}
}
