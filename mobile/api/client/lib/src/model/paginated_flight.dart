//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:my_api_client/src/model/flight_pagination.dart';
import 'package:built_collection/built_collection.dart';
import 'package:my_api_client/src/model/flight.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'paginated_flight.g.dart';

/// PaginatedFlight
///
/// Properties:
/// * [items] - List of items
/// * [pagination] - Pagination details when pagination is enabled
@BuiltValue()
abstract class PaginatedFlight implements Built<PaginatedFlight, PaginatedFlightBuilder> {
  /// List of items
  @BuiltValueField(wireName: r'items')
  BuiltList<Flight>? get items;

  /// Pagination details when pagination is enabled
  @BuiltValueField(wireName: r'pagination')
  FlightPagination? get pagination;

  PaginatedFlight._();

  factory PaginatedFlight([void updates(PaginatedFlightBuilder b)]) = _$PaginatedFlight;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PaginatedFlightBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PaginatedFlight> get serializer => _$PaginatedFlightSerializer();
}

class _$PaginatedFlightSerializer implements PrimitiveSerializer<PaginatedFlight> {
  @override
  final Iterable<Type> types = const [PaginatedFlight, _$PaginatedFlight];

  @override
  final String wireName = r'PaginatedFlight';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PaginatedFlight object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.items != null) {
      yield r'items';
      yield serializers.serialize(
        object.items,
        specifiedType: const FullType(BuiltList, [FullType(Flight)]),
      );
    }
    if (object.pagination != null) {
      yield r'pagination';
      yield serializers.serialize(
        object.pagination,
        specifiedType: const FullType(FlightPagination),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PaginatedFlight object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PaginatedFlightBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Flight)]),
          ) as BuiltList<Flight>;
          result.items.replace(valueDes);
          break;
        case r'pagination':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(FlightPagination),
          ) as FlightPagination;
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
  PaginatedFlight deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PaginatedFlightBuilder();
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

