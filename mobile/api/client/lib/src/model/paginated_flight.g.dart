// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'paginated_flight.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$PaginatedFlight extends PaginatedFlight {
  @override
  final BuiltList<Flight>? items;
  @override
  final FlightPagination? pagination;

  factory _$PaginatedFlight([void Function(PaginatedFlightBuilder)? updates]) =>
      (PaginatedFlightBuilder()..update(updates))._build();

  _$PaginatedFlight._({this.items, this.pagination}) : super._();
  @override
  PaginatedFlight rebuild(void Function(PaginatedFlightBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  PaginatedFlightBuilder toBuilder() => PaginatedFlightBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is PaginatedFlight &&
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
    return (newBuiltValueToStringHelper(r'PaginatedFlight')
          ..add('items', items)
          ..add('pagination', pagination))
        .toString();
  }
}

class PaginatedFlightBuilder
    implements Builder<PaginatedFlight, PaginatedFlightBuilder> {
  _$PaginatedFlight? _$v;

  ListBuilder<Flight>? _items;
  ListBuilder<Flight> get items => _$this._items ??= ListBuilder<Flight>();
  set items(ListBuilder<Flight>? items) => _$this._items = items;

  FlightPaginationBuilder? _pagination;
  FlightPaginationBuilder get pagination =>
      _$this._pagination ??= FlightPaginationBuilder();
  set pagination(FlightPaginationBuilder? pagination) =>
      _$this._pagination = pagination;

  PaginatedFlightBuilder() {
    PaginatedFlight._defaults(this);
  }

  PaginatedFlightBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items?.toBuilder();
      _pagination = $v.pagination?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(PaginatedFlight other) {
    _$v = other as _$PaginatedFlight;
  }

  @override
  void update(void Function(PaginatedFlightBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  PaginatedFlight build() => _build();

  _$PaginatedFlight _build() {
    _$PaginatedFlight _$result;
    try {
      _$result = _$v ??
          _$PaginatedFlight._(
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
            r'PaginatedFlight', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
