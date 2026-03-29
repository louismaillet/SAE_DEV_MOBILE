//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'airline.g.dart';

/// Airline
///
/// Properties:
/// * [id] - Airline identifier
/// * [name] - Airline name
/// * [icao] - Airline icao
@BuiltValue()
abstract class Airline implements Built<Airline, AirlineBuilder> {
  /// Airline identifier
  @BuiltValueField(wireName: r'id')
  int? get id;

  /// Airline name
  @BuiltValueField(wireName: r'name')
  String get name;

  /// Airline icao
  @BuiltValueField(wireName: r'icao')
  String get icao;

  Airline._();

  factory Airline([void updates(AirlineBuilder b)]) = _$Airline;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AirlineBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Airline> get serializer => _$AirlineSerializer();
}

class _$AirlineSerializer implements PrimitiveSerializer<Airline> {
  @override
  final Iterable<Type> types = const [Airline, _$Airline];

  @override
  final String wireName = r'Airline';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Airline object, {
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
    yield r'icao';
    yield serializers.serialize(
      object.icao,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Airline object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AirlineBuilder result,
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
        case r'icao':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.icao = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Airline deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AirlineBuilder();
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

