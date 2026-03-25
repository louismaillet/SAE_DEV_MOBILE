//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:my_api_client/src/model/airport_pagination.dart';
import 'package:built_collection/built_collection.dart';
import 'package:my_api_client/src/model/airport.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'paginated_airport.g.dart';

/// PaginatedAirport
///
/// Properties:
/// * [items] - List of items
/// * [pagination] - Pagination details when pagination is enabled
@BuiltValue()
abstract class PaginatedAirport implements Built<PaginatedAirport, PaginatedAirportBuilder> {
  /// List of items
  @BuiltValueField(wireName: r'items')
  BuiltList<Airport>? get items;

  /// Pagination details when pagination is enabled
  @BuiltValueField(wireName: r'pagination')
  AirportPagination? get pagination;

  PaginatedAirport._();

  factory PaginatedAirport([void updates(PaginatedAirportBuilder b)]) = _$PaginatedAirport;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PaginatedAirportBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PaginatedAirport> get serializer => _$PaginatedAirportSerializer();
}

class _$PaginatedAirportSerializer implements PrimitiveSerializer<PaginatedAirport> {
  @override
  final Iterable<Type> types = const [PaginatedAirport, _$PaginatedAirport];

  @override
  final String wireName = r'PaginatedAirport';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PaginatedAirport object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.items != null) {
      yield r'items';
      yield serializers.serialize(
        object.items,
        specifiedType: const FullType(BuiltList, [FullType(Airport)]),
      );
    }
    if (object.pagination != null) {
      yield r'pagination';
      yield serializers.serialize(
        object.pagination,
        specifiedType: const FullType(AirportPagination),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PaginatedAirport object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PaginatedAirportBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Airport)]),
          ) as BuiltList<Airport>;
          result.items.replace(valueDes);
          break;
        case r'pagination':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AirportPagination),
          ) as AirportPagination;
          result.pagination.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  PaginatedAirport deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PaginatedAirportBuilder();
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

