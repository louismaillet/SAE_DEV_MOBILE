//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'airport.g.dart';

/// Airport
///
/// Properties:
/// * [id] - Airport identifier
/// * [name] - Unique airport name
/// * [city] - Airport city
/// * [country] - Airport country
/// * [longitude] - Airport longitude
/// * [latitude] - Airport latitude
/// * [iata] - Airport iata code
@BuiltValue()
abstract class Airport implements Built<Airport, AirportBuilder> {
  /// Airport identifier
  @BuiltValueField(wireName: r'id')
  int? get id;

  /// Unique airport name
  @BuiltValueField(wireName: r'name')
  String get name;

  /// Airport city
  @BuiltValueField(wireName: r'city')
  String get city;

  /// Airport country
  @BuiltValueField(wireName: r'country')
  String get country;

  /// Airport longitude
  @BuiltValueField(wireName: r'longitude')
  num get longitude;

  /// Airport latitude
  @BuiltValueField(wireName: r'latitude')
  num get latitude;

  /// Airport iata code
  @BuiltValueField(wireName: r'iata')
  String get iata;

  Airport._();

  factory Airport([void updates(AirportBuilder b)]) = _$Airport;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AirportBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Airport> get serializer => _$AirportSerializer();
}

class _$AirportSerializer implements PrimitiveSerializer<Airport> {
  @override
  final Iterable<Type> types = const [Airport, _$Airport];

  @override
  final String wireName = r'Airport';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Airport object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.id != null) {
      yield r'id';
      yield serializers.serialize(
        object.id,
        specifiedType: const FullType(int),
      );
    }
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'city';
    yield serializers.serialize(
      object.city,
      specifiedType: const FullType(String),
    );
    yield r'country';
    yield serializers.serialize(
      object.country,
      specifiedType: const FullType(String),
    );
    yield r'longitude';
    yield serializers.serialize(
      object.longitude,
      specifiedType: const FullType(num),
    );
    yield r'latitude';
    yield serializers.serialize(
      object.latitude,
      specifiedType: const FullType(num),
    );
    yield r'iata';
    yield serializers.serialize(
      object.iata,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Airport object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AirportBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.id = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'city':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.city = valueDes;
          break;
        case r'country':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.country = valueDes;
          break;
        case r'longitude':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.longitude = valueDes;
          break;
        case r'latitude':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.latitude = valueDes;
          break;
        case r'iata':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.iata = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Airport deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AirportBuilder();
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

