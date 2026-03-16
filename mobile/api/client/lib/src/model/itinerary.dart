//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:my_api_client/src/model/flight.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'itinerary.g.dart';

/// Itinerary
///
/// Properties:
/// * [flights] 
@BuiltValue()
abstract class Itinerary implements Built<Itinerary, ItineraryBuilder> {
  @BuiltValueField(wireName: r'flights')
  BuiltList<Flight>? get flights;

  Itinerary._();

  factory Itinerary([void updates(ItineraryBuilder b)]) = _$Itinerary;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ItineraryBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Itinerary> get serializer => _$ItinerarySerializer();
}

class _$ItinerarySerializer implements PrimitiveSerializer<Itinerary> {
  @override
  final Iterable<Type> types = const [Itinerary, _$Itinerary];

  @override
  final String wireName = r'Itinerary';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Itinerary object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.flights != null) {
      yield r'flights';
      yield serializers.serialize(
        object.flights,
        specifiedType: const FullType(BuiltList, [FullType(Flight)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    Itinerary object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ItineraryBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'flights':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Flight)]),
          ) as BuiltList<Flight>;
          result.flights.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Itinerary deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ItineraryBuilder();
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

