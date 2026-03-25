import 'package:my_api_client/my_api_client.dart';

class BookmarkedFlight {
  final String number;
  final int departureAirportId;
  final int arrivalAirportId;
  final String departureAirportLabel;
  final String arrivalAirportLabel;
  final DateTime departureAt;
  final DateTime scheduledArrivalAt;

  const BookmarkedFlight({
    required this.number,
    required this.departureAirportId,
    required this.arrivalAirportId,
    required this.departureAirportLabel,
    required this.arrivalAirportLabel,
    required this.departureAt,
    required this.scheduledArrivalAt,
  });

  factory BookmarkedFlight.fromFlight(Flight flight) {
    return BookmarkedFlight(
      number: flight.number,
      departureAirportId: flight.departureAirportId,
      arrivalAirportId: flight.arrivalAirportId,
      departureAirportLabel:
          flight.departureAirport?.name ?? flight.departureAirportId.toString(),
      arrivalAirportLabel:
          flight.arrivalAirport?.name ?? flight.arrivalAirportId.toString(),
      departureAt: flight.departureAt,
      scheduledArrivalAt: flight.scheduledArrivalAt,
    );
  }

  factory BookmarkedFlight.fromJson(Map<String, dynamic> json) {
    return BookmarkedFlight(
      number: json['number'] as String,
      departureAirportId: json['departureAirportId'] as int,
      arrivalAirportId: json['arrivalAirportId'] as int,
      departureAirportLabel: json['departureAirportLabel'] as String,
      arrivalAirportLabel: json['arrivalAirportLabel'] as String,
      departureAt: DateTime.parse(json['departureAt'] as String),
      scheduledArrivalAt: DateTime.parse(json['scheduledArrivalAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'number': number,
      'departureAirportId': departureAirportId,
      'arrivalAirportId': arrivalAirportId,
      'departureAirportLabel': departureAirportLabel,
      'arrivalAirportLabel': arrivalAirportLabel,
      'departureAt': departureAt.toIso8601String(),
      'scheduledArrivalAt': scheduledArrivalAt.toIso8601String(),
    };
  }
}

class BookmarkedItinerary {
  final String id;
  final List<BookmarkedFlight> flights;
  final DateTime savedAt;

  const BookmarkedItinerary({
    required this.id,
    required this.flights,
    required this.savedAt,
  });

  int get stopCount => flights.isEmpty ? 0 : flights.length - 1;

  factory BookmarkedItinerary.fromItinerary(Itinerary itinerary) {
    final flights = itinerary.flights?.toList() ?? <Flight>[];

    return BookmarkedItinerary(
      id: buildIdFromFlights(flights),
      flights: flights.map(BookmarkedFlight.fromFlight).toList(),
      savedAt: DateTime.now(),
    );
  }

  factory BookmarkedItinerary.fromJson(Map<String, dynamic> json) {
    return BookmarkedItinerary(
      id: json['id'] as String,
      flights: (json['flights'] as List<dynamic>)
          .map(
            (flightJson) =>
                BookmarkedFlight.fromJson(flightJson as Map<String, dynamic>),
          )
          .toList(),
      savedAt: DateTime.parse(json['savedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'flights': flights.map((flight) => flight.toJson()).toList(),
      'savedAt': savedAt.toIso8601String(),
    };
  }

  static String buildIdFromFlights(List<Flight> flights) {
    return flights
        .map(
          (flight) => [
            flight.number,
            flight.departureAirportId,
            flight.arrivalAirportId,
            flight.departureAt.toIso8601String(),
            flight.scheduledArrivalAt.toIso8601String(),
          ].join('|'),
        )
        .join('::');
  }
}
