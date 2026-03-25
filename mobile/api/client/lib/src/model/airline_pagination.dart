//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'airline_pagination.g.dart';

/// AirlinePagination
///
/// Properties:
/// * [page] - Current page number
/// * [perPage] - Items per page
/// * [total] - Total number of items
/// * [pages] - Total number of pages
@BuiltValue()
abstract class AirlinePagination implements Built<AirlinePagination, AirlinePaginationBuilder> {
  /// Current page number
  @BuiltValueField(wireName: r'page')
  int? get page;

  /// Items per page
  @BuiltValueField(wireName: r'per_page')
  int? get perPage;

  /// Total number of items
  @BuiltValueField(wireName: r'total')
  int? get total;

  /// Total number of pages
  @BuiltValueField(wireName: r'pages')
  int? get pages;

  AirlinePagination._();

  factory AirlinePagination([void updates(AirlinePaginationBuilder b)]) = _$AirlinePagination;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AirlinePaginationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AirlinePagination> get serializer => _$AirlinePaginationSerializer();
}

class _$AirlinePaginationSerializer implements PrimitiveSerializer<AirlinePagination> {
  @override
  final Iterable<Type> types = const [AirlinePagination, _$AirlinePagination];

  @override
  final String wireName = r'AirlinePagination';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AirlinePagination object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.page != null) {
      yield r'page';
      yield serializers.serialize(
        object.page,
        specifiedType: const FullType(int),
      );
    }
    if (object.perPage != null) {
      yield r'per_page';
      yield serializers.serialize(
        object.perPage,
        specifiedType: const FullType(int),
      );
    }
    if (object.total != null) {
      yield r'total';
      yield serializers.serialize(
        object.total,
        specifiedType: const FullType(int),
      );
    }
    if (object.pages != null) {
      yield r'pages';
      yield serializers.serialize(
        object.pages,
        specifiedType: const FullType(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AirlinePagination object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AirlinePaginationBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'page':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.page = valueDes;
          break;
        case r'per_page':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.perPage = valueDes;
          break;
        case r'total':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.total = valueDes;
          break;
        case r'pages':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.pages = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AirlinePagination deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AirlinePaginationBuilder();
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

