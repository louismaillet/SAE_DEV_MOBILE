// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flight_pagination.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FlightPagination extends FlightPagination {
  @override
  final int? page;
  @override
  final int? perPage;
  @override
  final int? total;
  @override
  final int? pages;

  factory _$FlightPagination(
          [void Function(FlightPaginationBuilder)? updates]) =>
      (FlightPaginationBuilder()..update(updates))._build();

  _$FlightPagination._({this.page, this.perPage, this.total, this.pages})
      : super._();
  @override
  FlightPagination rebuild(void Function(FlightPaginationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FlightPaginationBuilder toBuilder() =>
      FlightPaginationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FlightPagination &&
        page == other.page &&
        perPage == other.perPage &&
        total == other.total &&
        pages == other.pages;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, page.hashCode);
    _$hash = $jc(_$hash, perPage.hashCode);
    _$hash = $jc(_$hash, total.hashCode);
    _$hash = $jc(_$hash, pages.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FlightPagination')
          ..add('page', page)
          ..add('perPage', perPage)
          ..add('total', total)
          ..add('pages', pages))
        .toString();
  }
}

class FlightPaginationBuilder
    implements Builder<FlightPagination, FlightPaginationBuilder> {
  _$FlightPagination? _$v;

  int? _page;
  int? get page => _$this._page;
  set page(int? page) => _$this._page = page;

  int? _perPage;
  int? get perPage => _$this._perPage;
  set perPage(int? perPage) => _$this._perPage = perPage;

  int? _total;
  int? get total => _$this._total;
  set total(int? total) => _$this._total = total;

  int? _pages;
  int? get pages => _$this._pages;
  set pages(int? pages) => _$this._pages = pages;

  FlightPaginationBuilder() {
    FlightPagination._defaults(this);
  }

  FlightPaginationBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _page = $v.page;
      _perPage = $v.perPage;
      _total = $v.total;
      _pages = $v.pages;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FlightPagination other) {
    _$v = other as _$FlightPagination;
  }

  @override
  void update(void Function(FlightPaginationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FlightPagination build() => _build();

  _$FlightPagination _build() {
    final _$result = _$v ??
        _$FlightPagination._(
          page: page,
          perPage: perPage,
          total: total,
          pages: pages,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
