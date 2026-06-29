import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111827),

      /// ✅ FIXED BACK BUTTON COLOR
      appBar: AppBar(
        backgroundColor: const Color(0xFF111827),
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white), // ✅ WHITE BACK ICON
        title: const Text(
          "Users",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                snapshot.error.toString(),
                style: const TextStyle(color: Colors.white),
              ),
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No Users Found",
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            );
          }

          final users = snapshot.data!.docs;

          return LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: constraints.maxWidth, // ✅ FULL WIDTH FIX
                  ),
                  child: DataTable(
                    columnSpacing: 40, // ✅ MORE SPACE BETWEEN COLUMNS
                    headingRowHeight: 60,
                    dataRowHeight: 65,

                    headingRowColor: WidgetStateProperty.all(
                      Colors.blueGrey.shade900,
                    ),

                    dataRowColor: WidgetStateProperty.all(
                      Colors.white.withValues(alpha: 0.05),
                    ),

                    border: TableBorder.all(color: Colors.white24),

                    columns:  [
                      DataColumn(label: headerText("Profile")),
                      DataColumn(label: headerText("Name")),
                      DataColumn(label: headerText("Email")),
                      DataColumn(label: headerText("Phone")),
                      DataColumn(label: headerText("Role")),
                    ],

                    rows: users.map((userDoc) {
                      final data =
                          userDoc.data() as Map<String, dynamic>;

                      final image = data['image'] ?? '';

                      return DataRow(
                        cells: [
                          /// PROFILE
                          DataCell(
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: Colors.blue,
                              backgroundImage:
                                  image.toString().isNotEmpty
                                      ? NetworkImage(image)
                                      : null,
                              child: image.toString().isEmpty
                                  ? Text(
                                      (data['name'] ?? 'U')[0]
                                          .toUpperCase(),
                                      style: const TextStyle(
                                          color: Colors.white),
                                    )
                                  : null,
                            ),
                          ),

                          /// NAME
                          DataCell(
                            Text(
                              data['name'] ?? 'No Name',
                              style:
                                  const TextStyle(color: Colors.white),
                            ),
                          ),

                          /// EMAIL
                          DataCell(
                            Text(
                              data['email'] ?? '',
                              style:
                                  const TextStyle(color: Colors.white),
                            ),
                          ),

                          /// PHONE
                          DataCell(
                            Text(
                              data['phone'] ?? 'No Phone',
                              style:
                                  const TextStyle(color: Colors.white),
                            ),
                          ),

                          /// ROLE
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: data['role'] == 'admin'
                                    ? Colors.red
                                    : Colors.green,
                                borderRadius:
                                    BorderRadius.circular(8),
                              ),
                              child: Text(
                                data['role'] ?? 'user',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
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

  /// ✅ REUSABLE HEADER STYLE
  static Widget headerText(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}