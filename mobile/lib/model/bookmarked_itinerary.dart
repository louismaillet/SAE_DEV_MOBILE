import 'package:my_api_client/my_api_client.dart';

class BookmarkedItinerary {
  final String id;
  final Map<String, dynamic> _itineraryJson;
  final DateTime savedAt;

  Itinerary? _cachedItinerary;

  BookmarkedItinerary({
    required this.id,
    required Map<String, dynamic> itineraryJson,
    required this.savedAt,
  }) : _itineraryJson = itineraryJson;

  Itinerary get itinerary {
    _cachedItinerary ??=
        standardSerializers.deserializeWith(
              Itinerary.serializer,
              _itineraryJson,
            )
            as Itinerary;
    return _cachedItinerary!;
  }

  List<Flight> get flights => itinerary.flights?.toList() ?? [];

  int get stopCount => flights.isEmpty ? 0 : flights.length - 1;

  factory BookmarkedItinerary.fromItinerary(Itinerary itinerary) {
    final flights = itinerary.flights?.toList() ?? <Flight>[];
    final itineraryJson =
        standardSerializers.serializeWith(Itinerary.serializer, itinerary)
            as Map<String, dynamic>;

    return BookmarkedItinerary(
      id: buildIdFromFlights(flights),
      itineraryJson: itineraryJson,
      savedAt: DateTime.now(),
    );
  }

  factory BookmarkedItinerary.fromJson(Map<String, dynamic> json) {
    return BookmarkedItinerary(
      id: json['id'] as String,
      itineraryJson: Map<String, dynamic>.from(json['itinerary'] as Map),
      savedAt: DateTime.parse(json['savedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'itinerary': _itineraryJson,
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
