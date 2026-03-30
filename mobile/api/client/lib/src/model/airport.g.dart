// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'airport.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Airport extends Airport {
  @override
  final int? id;
  @override
  final String name;
  @override
  final String city;
  @override
  final String country;
  @override
  final num longitude;
  @override
  final num latitude;
  @override
  final String iata;

  factory _$Airport([void Function(AirportBuilder)? updates]) =>
      (AirportBuilder()..update(updates))._build();

  _$Airport._(
      {this.id,
      required this.name,
      required this.city,
      required this.country,
      required this.longitude,
      required this.latitude,
      required this.iata})
      : super._();
  @override
  Airport rebuild(void Function(AirportBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AirportBuilder toBuilder() => AirportBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Airport &&
        id == other.id &&
        name == other.name &&
        city == other.city &&
        country == other.country &&
        longitude == other.longitude &&
        latitude == other.latitude &&
        iata == other.iata;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, city.hashCode);
    _$hash = $jc(_$hash, country.hashCode);
    _$hash = $jc(_$hash, longitude.hashCode);
    _$hash = $jc(_$hash, latitude.hashCode);
    _$hash = $jc(_$hash, iata.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Airport')
          ..add('id', id)
          ..add('name', name)
          ..add('city', city)
          ..add('country', country)
          ..add('longitude', longitude)
          ..add('latitude', latitude)
          ..add('iata', iata))
        .toString();
  }
}

class AirportBuilder implements Builder<Airport, AirportBuilder> {
  _$Airport? _$v;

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

  num? _longitude;
  num? get longitude => _$this._longitude;
  set longitude(num? longitude) => _$this._longitude = longitude;

  num? _latitude;
  num? get latitude => _$this._latitude;
  set latitude(num? latitude) => _$this._latitude = latitude;

  String? _iata;
  String? get iata => _$this._iata;
  set iata(String? iata) => _$this._iata = iata;

  AirportBuilder() {
    Airport._defaults(this);
  }

  AirportBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _city = $v.city;
      _country = $v.country;
      _longitude = $v.longitude;
      _latitude = $v.latitude;
      _iata = $v.iata;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Airport other) {
    _$v = other as _$Airport;
  }

  @override
  void update(void Function(AirportBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Airport build() => _build();

  _$Airport _build() {
    final _$result = _$v ??
        _$Airport._(
          id: id,
          name: BuiltValueNullFieldError.checkNotNull(name, r'Airport', 'name'),
          city: BuiltValueNullFieldError.checkNotNull(city, r'Airport', 'city'),
          country: BuiltValueNullFieldError.checkNotNull(
              country, r'Airport', 'country'),
          longitude: BuiltValueNullFieldError.checkNotNull(
              longitude, r'Airport', 'longitude'),
          latitude: BuiltValueNullFieldError.checkNotNull(
              latitude, r'Airport', 'latitude'),
          iata: BuiltValueNullFieldError.checkNotNull(iata, r'Airport', 'iata'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
