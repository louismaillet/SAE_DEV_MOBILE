// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paginated_airline.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PaginatedAirline extends PaginatedAirline {
  @override
  final BuiltList<Airline>? items;
  @override
  final AirlinePagination? pagination;

  factory _$PaginatedAirline(
          [void Function(PaginatedAirlineBuilder)? updates]) =>
      (PaginatedAirlineBuilder()..update(updates))._build();

  _$PaginatedAirline._({this.items, this.pagination}) : super._();
  @override
  PaginatedAirline rebuild(void Function(PaginatedAirlineBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PaginatedAirlineBuilder toBuilder() =>
      PaginatedAirlineBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PaginatedAirline &&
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
    return (newBuiltValueToStringHelper(r'PaginatedAirline')
          ..add('items', items)
          ..add('pagination', pagination))
        .toString();
  }
}

class PaginatedAirlineBuilder
    implements Builder<PaginatedAirline, PaginatedAirlineBuilder> {
  _$PaginatedAirline? _$v;

  ListBuilder<Airline>? _items;
  ListBuilder<Airline> get items => _$this._items ??= ListBuilder<Airline>();
  set items(ListBuilder<Airline>? items) => _$this._items = items;

  AirlinePaginationBuilder? _pagination;
  AirlinePaginationBuilder get pagination =>
      _$this._pagination ??= AirlinePaginationBuilder();
  set pagination(AirlinePaginationBuilder? pagination) =>
      _$this._pagination = pagination;

  PaginatedAirlineBuilder() {
    PaginatedAirline._defaults(this);
  }

  PaginatedAirlineBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items?.toBuilder();
      _pagination = $v.pagination?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PaginatedAirline other) {
    _$v = other as _$PaginatedAirline;
  }

  @override
  void update(void Function(PaginatedAirlineBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PaginatedAirline build() => _build();

  _$PaginatedAirline _build() {
    _$PaginatedAirline _$result;
    try {
      _$result = _$v ??
          _$PaginatedAirline._(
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
            r'PaginatedAirline', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
