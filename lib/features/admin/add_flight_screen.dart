import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AddFlightScreen extends StatefulWidget {
  @override
  _AddFlightScreenState createState() => _AddFlightScreenState();
}

class _AddFlightScreenState extends State<AddFlightScreen> {
  final _formKey = GlobalKey<FormState>();

  final airlineController = TextEditingController();
  final priceController = TextEditingController();
  final seatsController = TextEditingController();

  String? selectedFrom;
  String? selectedTo;

  DateTime? departureDate;
  TimeOfDay? departureTime;

  String? editingId;

  final List<String> airports = [
    "DEL - Delhi",
    "BOM - Mumbai",
    "BLR - Bangalore",
    "TRV - Trivandrum",
    "MAA - Chennai",
    "DXB - Dubai",
    "LHR - London",
  ];

  // ================= DATE =================
  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: departureDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() => departureDate = picked);
    }
  }

  // ================= TIME =================
  Future<void> pickTime() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: departureTime ?? TimeOfDay.now(),
    );

    if (picked != null) {
      setState(() => departureTime = picked);
    }
  }

  // ================= ADD / UPDATE =================
  Future<void> addOrUpdateFlight() async {
    if (_formKey.currentState!.validate() &&
        selectedFrom != null &&
        selectedTo != null &&
        departureDate != null &&
        departureTime != null) {
      final data = {
        "airline": airlineController.text.trim(),
        "from": selectedFrom,
        "to": selectedTo,
        "date": DateFormat('dd MMM yyyy').format(departureDate!),
        "time": departureTime!.format(context),
        "price": double.parse(priceController.text),
        "seats": int.parse(seatsController.text),
        "createdAt": Timestamp.now(),
      };

      if (editingId == null) {
        await FirebaseFirestore.instance.collection('flights').add(data);
      } else {
        await FirebaseFirestore.instance
            .collection('flights')
            .doc(editingId)
            .update(data);
      }

      clearForm();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(editingId == null ? "Flight Added" : "Flight Updated"),
        ),
      );
    }
  }

  // ================= DELETE =================
  void deleteFlight(String id) {
    FirebaseFirestore.instance.collection('flights').doc(id).delete();
  }

  // ================= EDIT =================
  void editFlight(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;

    airlineController.text = data['airline'];
    priceController.text = data['price'].toString();
    seatsController.text = data['seats'].toString();

    selectedFrom = data['from'];
    selectedTo = data['to'];

    // 🔥 Restore date & time when editing
    departureDate =
        DateFormat('dd MMM yyyy').parse(data['date']);

    final timeParts = data['time'].split(" ");
    final hm = timeParts[0].split(":");
    int hour = int.parse(hm[0]);
    int minute = int.parse(hm[1]);

    if (timeParts[1] == "PM" && hour != 12) hour += 12;
    if (timeParts[1] == "AM" && hour == 12) hour = 0;

    departureTime = TimeOfDay(hour: hour, minute: minute);

    editingId = doc.id;

    setState(() {});
  }

  // ================= CLEAR =================
  void clearForm() {
    airlineController.clear();
    priceController.clear();
    seatsController.clear();

    setState(() {
      selectedFrom = null;
      selectedTo = null;
      departureDate = null;
      departureTime = null;
      editingId = null;
    });
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text("Add Flight"),
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 500),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                /// ================= FORM =================
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: airlineController,
                          style: TextStyle(color: Colors.white),
                          decoration: inputStyle("Airline Name"),
                          validator: (v) => v!.isEmpty ? "Enter airline" : null,
                        ),

                        SizedBox(height: 12),

                        dropdown("From", selectedFrom,
                            (val) => setState(() => selectedFrom = val)),

                        SizedBox(height: 12),

                        dropdown("To", selectedTo,
                            (val) => setState(() => selectedTo = val)),

                        SizedBox(height: 12),

                        TextFormField(
                          controller: priceController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: Colors.white),
                          decoration: inputStyle("Price"),
                          validator: (v) => v!.isEmpty ? "Enter price" : null,
                        ),

                        SizedBox(height: 12),

                        TextFormField(
                          controller: seatsController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: Colors.white),
                          decoration: inputStyle("Seats"),
                          validator: (v) => v!.isEmpty ? "Enter seats" : null,
                        ),

                        SizedBox(height: 12),

                        /// ✅ DATE & TIME
                        Row(
                          children: [
                            buildButton(
                              "Select Date",
                              departureDate == null
                                  ? ""
                                  : DateFormat('dd MMM yyyy')
                                      .format(departureDate!),
                              pickDate,
                            ),
                            SizedBox(width: 10),
                            buildButton(
                              "Select Time",
                              departureTime == null
                                  ? ""
                                  : departureTime!.format(context),
                              pickTime,
                            ),
                          ],
                        ),

                        SizedBox(height: 20),

                        SizedBox(
                          width: 200,
                          child: ElevatedButton(
                            onPressed: addOrUpdateFlight,
                            child: Text(
                              editingId == null
                                  ? "Add Flight"
                                  : "Update Flight",
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20),

                /// ================= LIST =================
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('flights')
                      .orderBy('createdAt', descending: true)
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return CircularProgressIndicator();
                    }

                    var flights = snapshot.data!.docs;

                    if (flights.isEmpty) {
                      return Text("No Flights",
                          style: TextStyle(color: Colors.white));
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: flights.length,
                      itemBuilder: (context, index) {
                        var doc = flights[index];
                        var data = doc.data() as Map<String, dynamic>;

                        return Card(
                          color: Colors.white10,
                          child: ListTile(
                            leading: Icon(Icons.flight, color: Colors.white),
                            title: Text(data['airline'],
                                style: TextStyle(color: Colors.white)),
                            subtitle: Text(
                              "${data['from']} → ${data['to']}\n"
                              "${data['date']} | ${data['time']}\n"
                              "₹${data['price']} | Seats: ${data['seats']}",
                              style: TextStyle(color: Colors.white70),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () => editFlight(doc),
                                ),
                                IconButton(
                                  icon: Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => deleteFlight(doc.id),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= WIDGETS =================

  Widget buildButton(String title, String value, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white24),
          ),
          child: Column(
            children: [
              Text(title, style: TextStyle(color: Colors.white54)),
              SizedBox(height: 5),
              Text(
                value.isEmpty ? "Tap to select" : value,
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget dropdown(
      String hint, String? value, Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      dropdownColor: Colors.black,
      style: TextStyle(color: Colors.white),
      decoration: inputStyle(hint),
      items: airports.map((airport) {
        return DropdownMenuItem(
          value: airport,
          child: Text(airport),
        );
      }).toList(),
      onChanged: onChanged,
      validator: (v) => v == null ? "Select $hint" : null,
    );
  }

  InputDecoration inputStyle(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: Colors.white38),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.05),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}