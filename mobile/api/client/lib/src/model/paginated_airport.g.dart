// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paginated_airport.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PaginatedAirport extends PaginatedAirport {
  @override
  final BuiltList<Airport>? items;
  @override
  final AirportPagination? pagination;

  factory _$PaginatedAirport(
          [void Function(PaginatedAirportBuilder)? updates]) =>
      (PaginatedAirportBuilder()..update(updates))._build();

  _$PaginatedAirport._({this.items, this.pagination}) : super._();
  @override
  PaginatedAirport rebuild(void Function(PaginatedAirportBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PaginatedAirportBuilder toBuilder() =>
      PaginatedAirportBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PaginatedAirport &&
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
    return (newBuiltValueToStringHelper(r'PaginatedAirport')
          ..add('items', items)
          ..add('pagination', pagination))
        .toString();
  }
}

class PaginatedAirportBuilder
    implements Builder<PaginatedAirport, PaginatedAirportBuilder> {
  _$PaginatedAirport? _$v;

  ListBuilder<Airport>? _items;
  ListBuilder<Airport> get items => _$this._items ??= ListBuilder<Airport>();
  set items(ListBuilder<Airport>? items) => _$this._items = items;

  AirportPaginationBuilder? _pagination;
  AirportPaginationBuilder get pagination =>
      _$this._pagination ??= AirportPaginationBuilder();
  set pagination(AirportPaginationBuilder? pagination) =>
      _$this._pagination = pagination;

  PaginatedAirportBuilder() {
    PaginatedAirport._defaults(this);
  }

  PaginatedAirportBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items?.toBuilder();
      _pagination = $v.pagination?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PaginatedAirport other) {
    _$v = other as _$PaginatedAirport;
  }

  @override
  void update(void Function(PaginatedAirportBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PaginatedAirport build() => _build();

  _$PaginatedAirport _build() {
    _$PaginatedAirport _$result;
    try {
      _$result = _$v ??
          _$PaginatedAirport._(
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
            r'PaginatedAirport', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
