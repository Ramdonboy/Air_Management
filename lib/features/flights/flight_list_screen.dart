import 'package:flutter/material.dart';
import '../../services/flight_service.dart';
import '../../models/flight_model.dart';

class FlightListScreen extends StatelessWidget {
  final FlightService _service = FlightService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Flights")),
      body: StreamBuilder<List<FlightModel>>(
        stream: _service.getFlights(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("No flights found"));
          }

          final flights = snapshot.data!;

          return ListView.builder(
            itemCount: flights.length,
            itemBuilder: (context, index) {
              final flight = flights[index];

              return Card(
                margin: EdgeInsets.all(12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        flight.airlineName,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),

                      Text("${flight.source} → ${flight.destination}"),
                      Text(
                        "${flight.departureTime} - ${flight.arrivalTime}",
                      ),

                      SizedBox(height: 8),

                      Text(
                        "₹${flight.price}",
                        style: TextStyle(color: Colors.blue),
                      ),

                      SizedBox(height: 10),

                      ElevatedButton(
                        onPressed: () {
                          print("Booking flight: ${flight.id}");
                        },
                        child: Text("Book Now"),
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}