// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'airport_pagination.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AirportPagination extends AirportPagination {
  @override
  final int? page;
  @override
  final int? perPage;
  @override
  final int? total;
  @override
  final int? pages;

  factory _$AirportPagination(
          [void Function(AirportPaginationBuilder)? updates]) =>
      (AirportPaginationBuilder()..update(updates))._build();

  _$AirportPagination._({this.page, this.perPage, this.total, this.pages})
      : super._();
  @override
  AirportPagination rebuild(void Function(AirportPaginationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AirportPaginationBuilder toBuilder() =>
      AirportPaginationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AirportPagination &&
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
    return (newBuiltValueToStringHelper(r'AirportPagination')
          ..add('page', page)
          ..add('perPage', perPage)
          ..add('total', total)
          ..add('pages', pages))
        .toString();
  }
}

class AirportPaginationBuilder
    implements Builder<AirportPagination, AirportPaginationBuilder> {
  _$AirportPagination? _$v;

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

  AirportPaginationBuilder() {
    AirportPagination._defaults(this);
  }

  AirportPaginationBuilder get _$this {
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
  void replace(AirportPagination other) {
    _$v = other as _$AirportPagination;
  }

  @override
  void update(void Function(AirportPaginationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AirportPagination build() => _build();

  _$AirportPagination _build() {
    final _$result = _$v ??
        _$AirportPagination._(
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
