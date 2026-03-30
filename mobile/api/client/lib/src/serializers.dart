//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_import

import 'package:one_of_serializer/any_of_serializer.dart';
import 'package:one_of_serializer/one_of_serializer.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/serializer.dart';
import 'package:built_value/standard_json_plugin.dart';
import 'package:built_value/iso_8601_date_time_serializer.dart';
import 'package:my_api_client/src/date_serializer.dart';
import 'package:my_api_client/src/model/date.dart';

import 'package:my_api_client/src/model/airline.dart';
import 'package:my_api_client/src/model/airline_pagination.dart';
import 'package:my_api_client/src/model/airport.dart';
import 'package:my_api_client/src/model/airport_pagination.dart';
import 'package:my_api_client/src/model/flight.dart';
import 'package:my_api_client/src/model/flight_pagination.dart';
import 'package:my_api_client/src/model/itinerary.dart';
import 'package:my_api_client/src/model/itinerary_search_pagination.dart';
import 'package:my_api_client/src/model/paginated_airline.dart';
import 'package:my_api_client/src/model/paginated_airport.dart';
import 'package:my_api_client/src/model/paginated_flight.dart';
import 'package:my_api_client/src/model/paginated_itinerary_search.dart';

part 'serializers.g.dart';

@SerializersFor([
  Airline,
  AirlinePagination,
  Airport,
  AirportPagination,
  Flight,
  FlightPagination,
  Itinerary,
  ItinerarySearchPagination,
  PaginatedAirline,
  PaginatedAirport,
  PaginatedFlight,
  PaginatedItinerarySearch,
])
Serializers serializers = (_$serializers.toBuilder()
      ..add(const OneOfSerializer())
      ..add(const AnyOfSerializer())
      ..add(const DateSerializer())
      ..add(Iso8601DateTimeSerializer())
    ).build();

Serializers standardSerializers =
    (serializers.toBuilder()..addPlugin(StandardJsonPlugin())).build();
