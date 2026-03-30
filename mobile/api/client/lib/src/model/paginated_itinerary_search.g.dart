// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paginated_itinerary_search.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PaginatedItinerarySearch extends PaginatedItinerarySearch {
  @override
  final BuiltList<Itinerary>? items;
  @override
  final ItinerarySearchPagination? pagination;

  factory _$PaginatedItinerarySearch(
          [void Function(PaginatedItinerarySearchBuilder)? updates]) =>
      (PaginatedItinerarySearchBuilder()..update(updates))._build();

  _$PaginatedItinerarySearch._({this.items, this.pagination}) : super._();
  @override
  PaginatedItinerarySearch rebuild(
          void Function(PaginatedItinerarySearchBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PaginatedItinerarySearchBuilder toBuilder() =>
      PaginatedItinerarySearchBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PaginatedItinerarySearch &&
        items == other.items &&
        pagination == other.pagination;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, pagination.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'PaginatedItinerarySearch')
          ..add('items', items)
          ..add('pagination', pagination))
        .toString();
  }
}

class PaginatedItinerarySearchBuilder
    implements
        Builder<PaginatedItinerarySearch, PaginatedItinerarySearchBuilder> {
  _$PaginatedItinerarySearch? _$v;

  ListBuilder<Itinerary>? _items;
  ListBuilder<Itinerary> get items =>
      _$this._items ??= ListBuilder<Itinerary>();
  set items(ListBuilder<Itinerary>? items) => _$this._items = items;

  ItinerarySearchPaginationBuilder? _pagination;
  ItinerarySearchPaginationBuilder get pagination =>
      _$this._pagination ??= ItinerarySearchPaginationBuilder();
  set pagination(ItinerarySearchPaginationBuilder? pagination) =>
      _$this._pagination = pagination;

  PaginatedItinerarySearchBuilder() {
    PaginatedItinerarySearch._defaults(this);
  }

  PaginatedItinerarySearchBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items?.toBuilder();
      _pagination = $v.pagination?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PaginatedItinerarySearch other) {
    _$v = other as _$PaginatedItinerarySearch;
  }

  @override
  void update(void Function(PaginatedItinerarySearchBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PaginatedItinerarySearch build() => _build();

  _$PaginatedItinerarySearch _build() {
    _$PaginatedItinerarySearch _$result;
    try {
      _$result = _$v ??
          _$PaginatedItinerarySearch._(
            items: _items?.build(),
            pagination: _pagination?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        _items?.build();
        _$failedField = 'pagination';
        _pagination?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'PaginatedItinerarySearch', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
