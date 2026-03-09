// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'airport_embedded.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AirportEmbedded extends AirportEmbedded {
  @override
  final int? id;
  @override
  final String? name;
  @override
  final String? city;
  @override
  final String? country;

  factory _$AirportEmbedded([void Function(AirportEmbeddedBuilder)? updates]) =>
      (AirportEmbeddedBuilder()..update(updates))._build();

  _$AirportEmbedded._({this.id, this.name, this.city, this.country})
      : super._();
  @override
  AirportEmbedded rebuild(void Function(AirportEmbeddedBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AirportEmbeddedBuilder toBuilder() => AirportEmbeddedBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AirportEmbedded &&
        id == other.id &&
        name == other.name &&
        city == other.city &&
        country == other.country;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, city.hashCode);
    _$hash = $jc(_$hash, country.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AirportEmbedded')
          ..add('id', id)
          ..add('name', name)
          ..add('city', city)
          ..add('country', country))
        .toString();
  }
}

class AirportEmbeddedBuilder
    implements Builder<AirportEmbedded, AirportEmbeddedBuilder> {
  _$AirportEmbedded? _$v;

  int? _id;
  int? get id => _$this._id;
  set id(int? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _city;
  String? get city => _$this._city;
  set city(String? city) => _$this._city = city;

  String? _country;
  String? get country => _$this._country;
  set country(String? country) => _$this._country = country;

  AirportEmbeddedBuilder() {
    AirportEmbedded._defaults(this);
  }

  AirportEmbeddedBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _city = $v.city;
      _country = $v.country;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AirportEmbedded other) {
    _$v = other as _$AirportEmbedded;
  }

  @override
  void update(void Function(AirportEmbeddedBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AirportEmbedded build() => _build();

  _$AirportEmbedded _build() {
    final _$result = _$v ??
        _$AirportEmbedded._(
          id: id,
          name: name,
          city: city,
          country: country,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
