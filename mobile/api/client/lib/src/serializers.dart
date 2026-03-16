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
import 'package:my_api_client/src/model/airport.dart';
import 'package:my_api_client/src/model/airport_embedded.dart';
import 'package:my_api_client/src/model/flight.dart';
import 'package:my_api_client/src/model/itinerary.dart';

part 'serializers.g.dart';

@SerializersFor([
  Airline,
  Airport,
  AirportEmbedded,
  Flight,
  Itinerary,
])
Serializers serializers = (_$serializers.toBuilder()
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Airline)]),
        () => ListBuilder<Airline>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Itinerary)]),
        () => ListBuilder<Itinerary>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Flight)]),
        () => ListBuilder<Flight>(),
      )
      ..addBuilderFactory(
        const FullType(BuiltList, [FullType(Airport)]),
        () => ListBuilder<Airport>(),
      )
      ..add(const OneOfSerializer())
      ..add(const AnyOfSerializer())
      ..add(const DateSerializer())
      ..add(Iso8601DateTimeSerializer())
    ).build();

Serializers standardSerializers =
    (serializers.toBuilder()..addPlugin(StandardJsonPlugin())).build();
