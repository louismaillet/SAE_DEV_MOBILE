import 'package:my_api_client/my_api_client.dart';

class RecentSearch {
  final String id;
  final Map<String, dynamic> _departureJson;
  final Map<String, dynamic> _arrivalJson;
  final String? departureDate;
  final DateTime searchedAt;

  Airport? _cachedDeparture;
  Airport? _cachedArrival;

  RecentSearch({
    required this.id,
    required Map<String, dynamic> departureJson,
    required Map<String, dynamic> arrivalJson,
    this.departureDate,
    required this.searchedAt,
  }) : _departureJson = departureJson,
       _arrivalJson = arrivalJson;

  Airport get departureAirport {
    _cachedDeparture ??=
        standardSerializers.deserializeWith(Airport.serializer, _departureJson)
            as Airport;
    return _cachedDeparture!;
  }

  Airport get arrivalAirport {
    _cachedArrival ??=
        standardSerializers.deserializeWith(Airport.serializer, _arrivalJson)
            as Airport;
    return _cachedArrival!;
  }

  factory RecentSearch.fromAirports({
    required Airport departure,
    required Airport arrival,
    String? departureDate,
  }) {
    final depJson =
        standardSerializers.serializeWith(Airport.serializer, departure)
            as Map<String, dynamic>;
    final arrJson =
        standardSerializers.serializeWith(Airport.serializer, arrival)
            as Map<String, dynamic>;

    return RecentSearch(
      id: '${departure.id}-${arrival.id}',
      departureJson: depJson,
      arrivalJson: arrJson,
      departureDate: departureDate,
      searchedAt: DateTime.now(),
    );
  }

  factory RecentSearch.fromJson(Map<String, dynamic> json) {
    return RecentSearch(
      id: json['id'] as String,
      departureJson: Map<String, dynamic>.from(json['departure'] as Map),
      arrivalJson: Map<String, dynamic>.from(json['arrival'] as Map),
      departureDate: json['departureDate'] as String?,
      searchedAt: DateTime.parse(json['searchedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'departure': _departureJson,
      'arrival': _arrivalJson,
      'departureDate': departureDate,
      'searchedAt': searchedAt.toIso8601String(),
    };
  }
}
