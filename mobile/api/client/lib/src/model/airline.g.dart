// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'airline.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Airline extends Airline {
  @override
  final int? id;
  @override
  final String name;

  factory _$Airline([void Function(AirlineBuilder)? updates]) =>
      (AirlineBuilder()..update(updates))._build();

  _$Airline._({this.id, required this.name}) : super._();
  @override
  Airline rebuild(void Function(AirlineBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AirlineBuilder toBuilder() => AirlineBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Airline && id == other.id && name == other.name;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Airline')
          ..add('id', id)
          ..add('name', name))
        .toString();
  }
}

class AirlineBuilder implements Builder<Airline, AirlineBuilder> {
  _$Airline? _$v;

  int? _id;
  int? get id => _$this._id;
  set id(int? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  AirlineBuilder() {
    Airline._defaults(this);
  }

  AirlineBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Airline other) {
    _$v = other as _$Airline;
  }

  @override
  void update(void Function(AirlineBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Airline build() => _build();

  _$Airline _build() {
    final _$result = _$v ??
        _$Airline._(
          id: id,
          name: BuiltValueNullFieldError.checkNotNull(name, r'Airline', 'name'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
