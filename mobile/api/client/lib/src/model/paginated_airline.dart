//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:my_api_client/src/model/airline.dart';
import 'package:built_collection/built_collection.dart';
import 'package:my_api_client/src/model/airline_pagination.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'paginated_airline.g.dart';

/// PaginatedAirline
///
/// Properties:
/// * [items] - List of items
/// * [pagination] - Pagination details when pagination is enabled
@BuiltValue()
abstract class PaginatedAirline implements Built<PaginatedAirline, PaginatedAirlineBuilder> {
  /// List of items
  @BuiltValueField(wireName: r'items')
  BuiltList<Airline>? get items;

  /// Pagination details when pagination is enabled
  @BuiltValueField(wireName: r'pagination')
  AirlinePagination? get pagination;

  PaginatedAirline._();

  factory PaginatedAirline([void updates(PaginatedAirlineBuilder b)]) = _$PaginatedAirline;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PaginatedAirlineBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PaginatedAirline> get serializer => _$PaginatedAirlineSerializer();
}

class _$PaginatedAirlineSerializer implements PrimitiveSerializer<PaginatedAirline> {
  @override
  final Iterable<Type> types = const [PaginatedAirline, _$PaginatedAirline];

  @override
  final String wireName = r'PaginatedAirline';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PaginatedAirline object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.items != null) {
      yield r'items';
      yield serializers.serialize(
        object.items,
        specifiedType: const FullType(BuiltList, [FullType(Airline)]),
      );
    }
    if (object.pagination != null) {
      yield r'pagination';
      yield serializers.serialize(
        object.pagination,
        specifiedType: const FullType(AirlinePagination),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PaginatedAirline object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PaginatedAirlineBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Airline)]),
          ) as BuiltList<Airline>;
          result.items.replace(valueDes);
          break;
        case r'pagination':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AirlinePagination),
          ) as AirlinePagination;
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
  PaginatedAirline deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PaginatedAirlineBuilder();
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

