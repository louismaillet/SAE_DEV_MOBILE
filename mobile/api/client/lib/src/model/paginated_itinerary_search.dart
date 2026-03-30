//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:my_api_client/src/model/itinerary.dart';
import 'package:my_api_client/src/model/itinerary_search_pagination.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'paginated_itinerary_search.g.dart';

/// PaginatedItinerarySearch
///
/// Properties:
/// * [items] - List of items
/// * [pagination] - Pagination details when pagination is enabled
@BuiltValue()
abstract class PaginatedItinerarySearch implements Built<PaginatedItinerarySearch, PaginatedItinerarySearchBuilder> {
  /// List of items
  @BuiltValueField(wireName: r'items')
  BuiltList<Itinerary>? get items;

  /// Pagination details when pagination is enabled
  @BuiltValueField(wireName: r'pagination')
  ItinerarySearchPagination? get pagination;

  PaginatedItinerarySearch._();

  factory PaginatedItinerarySearch([void updates(PaginatedItinerarySearchBuilder b)]) = _$PaginatedItinerarySearch;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(PaginatedItinerarySearchBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<PaginatedItinerarySearch> get serializer => _$PaginatedItinerarySearchSerializer();
}

class _$PaginatedItinerarySearchSerializer implements PrimitiveSerializer<PaginatedItinerarySearch> {
  @override
  final Iterable<Type> types = const [PaginatedItinerarySearch, _$PaginatedItinerarySearch];

  @override
  final String wireName = r'PaginatedItinerarySearch';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    PaginatedItinerarySearch object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.items != null) {
      yield r'items';
      yield serializers.serialize(
        object.items,
        specifiedType: const FullType(BuiltList, [FullType(Itinerary)]),
      );
    }
    if (object.pagination != null) {
      yield r'pagination';
      yield serializers.serialize(
        object.pagination,
        specifiedType: const FullType(ItinerarySearchPagination),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    PaginatedItinerarySearch object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required PaginatedItinerarySearchBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Itinerary)]),
          ) as BuiltList<Itinerary>;
          result.items.replace(valueDes);
          break;
        case r'pagination':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ItinerarySearchPagination),
          ) as ItinerarySearchPagination;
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
  PaginatedItinerarySearch deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = PaginatedItinerarySearchBuilder();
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

