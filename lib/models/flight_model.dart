class FlightModel {
  final String? id;
  final String airlineName;
  final String source;
  final String destination;
  final String departureTime;
  final String arrivalTime;
  final int price;
  final int seats;

  FlightModel({
    this.id,
    required this.airlineName,
    required this.source,
    required this.destination,
    required this.departureTime,
    required this.arrivalTime,
    required this.price,
    required this.seats,
  });

  Map<String, dynamic> toMap() {
    return {
      'airline': airlineName,
      'from': source,
      'to': destination,
      'departureTime': departureTime, // ✅ FIXED KEY
      'arrivalTime': arrivalTime,     // ✅ FIXED KEY
      'price': price,
      'seats': seats,
    };
  }

  factory FlightModel.fromMap(String id, Map<String, dynamic> map) {
    return FlightModel(
      id: id,
      airlineName: map['airline'] ?? '',
      source: map['from'] ?? '',
      destination: map['to'] ?? '',
      departureTime: map['departureTime'] ?? '',
      arrivalTime: map['arrivalTime'] ?? '',
      price: (map['price'] ?? 0) as int,
      seats: (map['seats'] ?? 0) as int,
    );
  }
}