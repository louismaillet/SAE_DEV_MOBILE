//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'airport_embedded.g.dart';

/// AirportEmbedded
///
/// Properties:
/// * [id] 
/// * [name] 
/// * [city] 
/// * [country] 
/// * [coordinateX] 
/// * [coordinateY] 
@BuiltValue()
abstract class AirportEmbedded implements Built<AirportEmbedded, AirportEmbeddedBuilder> {
  @BuiltValueField(wireName: r'id')
  int? get id;

  @BuiltValueField(wireName: r'name')
  String? get name;

  @BuiltValueField(wireName: r'city')
  String? get city;

  @BuiltValueField(wireName: r'country')
  String? get country;

  @BuiltValueField(wireName: r'coordinate_x')
  num? get coordinateX;

  @BuiltValueField(wireName: r'coordinate_y')
  num? get coordinateY;

  AirportEmbedded._();

  factory AirportEmbedded([void updates(AirportEmbeddedBuilder b)]) = _$AirportEmbedded;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AirportEmbeddedBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AirportEmbedded> get serializer => _$AirportEmbeddedSerializer();
}

class _$AirportEmbeddedSerializer implements PrimitiveSerializer<AirportEmbedded> {
  @override
  final Iterable<Type> types = const [AirportEmbedded, _$AirportEmbedded];

  @override
  final String wireName = r'AirportEmbedded';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AirportEmbedded object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.id != null) {
      yield r'id';
      yield serializers.serialize(
        object.id,
        specifiedType: const FullType(int),
      );
    }
    if (object.name != null) {
      yield r'name';
      yield serializers.serialize(
        object.name,
        specifiedType: const FullType(String),
      );
    }
    if (object.city != null) {
      yield r'city';
      yield serializers.serialize(
        object.city,
        specifiedType: const FullType(String),
      );
    }
    if (object.country != null) {
      yield r'country';
      yield serializers.serialize(
        object.country,
        specifiedType: const FullType(String),
      );
    }
    if (object.coordinateX != null) {
      yield r'coordinate_x';
      yield serializers.serialize(
        object.coordinateX,
        specifiedType: const FullType(num),
      );
    }
    if (object.coordinateY != null) {
      yield r'coordinate_y';
      yield serializers.serialize(
        object.coordinateY,
        specifiedType: const FullType(num),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AirportEmbedded object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AirportEmbeddedBuilder result,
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
        case r'coordinate_x':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.coordinateX = valueDes;
          break;
        case r'coordinate_y':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(num),
          ) as num;
          result.coordinateY = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AirportEmbedded deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AirportEmbeddedBuilder();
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

