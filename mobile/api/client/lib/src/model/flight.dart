//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:my_api_client/src/model/airport_embedded.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'flight.g.dart';

/// Flight
///
/// Properties:
/// * [airlineId] - Airline identifier
/// * [number] - Flight number
/// * [departureAt] - Departure datetime (ISO 8601)
/// * [departureAirportId] 
/// * [departureTerminal] 
/// * [arrivalAirportId] 
/// * [arrivalTerminal] 
/// * [scheduledArrivalAt] - Scheduled arrival datetime (ISO 8601)
/// * [departureAirport] 
/// * [arrivalAirport] 
@BuiltValue()
abstract class Flight implements Built<Flight, FlightBuilder> {
  /// Airline identifier
  @BuiltValueField(wireName: r'airline_id')
  int get airlineId;

  /// Flight number
  @BuiltValueField(wireName: r'number')
  String get number;

  /// Departure datetime (ISO 8601)
  @BuiltValueField(wireName: r'departure_at')
  DateTime get departureAt;

  @BuiltValueField(wireName: r'departure_airport_id')
  int get departureAirportId;

  @BuiltValueField(wireName: r'departure_terminal')
  String get departureTerminal;

  @BuiltValueField(wireName: r'arrival_airport_id')
  int get arrivalAirportId;

  @BuiltValueField(wireName: r'arrival_terminal')
  String get arrivalTerminal;

  /// Scheduled arrival datetime (ISO 8601)
  @BuiltValueField(wireName: r'scheduled_arrival_at')
  DateTime get scheduledArrivalAt;

  @BuiltValueField(wireName: r'departure_airport')
  AirportEmbedded? get departureAirport;

  @BuiltValueField(wireName: r'arrival_airport')
  AirportEmbedded? get arrivalAirport;

  Flight._();

  factory Flight([void updates(FlightBuilder b)]) = _$Flight;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FlightBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Flight> get serializer => _$FlightSerializer();
}

class _$FlightSerializer implements PrimitiveSerializer<Flight> {
  @override
  final Iterable<Type> types = const [Flight, _$Flight];

  @override
  final String wireName = r'Flight';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Flight object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'airline_id';
    yield serializers.serialize(
      object.airlineId,
      specifiedType: const FullType(int),
    );
    yield r'number';
    yield serializers.serialize(
      object.number,
      specifiedType: const FullType(String),
    );
    yield r'departure_at';
    yield serializers.serialize(
      object.departureAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'departure_airport_id';
    yield serializers.serialize(
      object.departureAirportId,
      specifiedType: const FullType(int),
    );
    yield r'departure_terminal';
    yield serializers.serialize(
      object.departureTerminal,
      specifiedType: const FullType(String),
    );
    yield r'arrival_airport_id';
    yield serializers.serialize(
      object.arrivalAirportId,
      specifiedType: const FullType(int),
    );
    yield r'arrival_terminal';
    yield serializers.serialize(
      object.arrivalTerminal,
      specifiedType: const FullType(String),
    );
    yield r'scheduled_arrival_at';
    yield serializers.serialize(
      object.scheduledArrivalAt,
      specifiedType: const FullType(DateTime),
    );
    if (object.departureAirport != null) {
      yield r'departure_airport';
      yield serializers.serialize(
        object.departureAirport,
        specifiedType: const FullType(AirportEmbedded),
      );
    }
    if (object.arrivalAirport != null) {
      yield r'arrival_airport';
      yield serializers.serialize(
        object.arrivalAirport,
        specifiedType: const FullType(AirportEmbedded),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    Flight object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FlightBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'airline_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.airlineId = valueDes;
          break;
        case r'number':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.number = valueDes;
          break;
        case r'departure_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.departureAt = valueDes;
          break;
        case r'departure_airport_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.departureAirportId = valueDes;
          break;
        case r'departure_terminal':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.departureTerminal = valueDes;
          break;
        case r'arrival_airport_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.arrivalAirportId = valueDes;
          break;
        case r'arrival_terminal':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.arrivalTerminal = valueDes;
          break;
        case r'scheduled_arrival_at':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.scheduledArrivalAt = valueDes;
          break;
        case r'departure_airport':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AirportEmbedded),
          ) as AirportEmbedded;
          result.departureAirport.replace(valueDes);
          break;
        case r'arrival_airport':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AirportEmbedded),
          ) as AirportEmbedded;
          result.arrivalAirport.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Flight deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FlightBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}

