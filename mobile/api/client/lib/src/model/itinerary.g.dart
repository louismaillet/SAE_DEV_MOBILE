// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'itinerary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Itinerary extends Itinerary {
  @override
  final BuiltList<Flight>? flights;

  factory _$Itinerary([void Function(ItineraryBuilder)? updates]) =>
      (ItineraryBuilder()..update(updates))._build();

  _$Itinerary._({this.flights}) : super._();
  @override
  Itinerary rebuild(void Function(ItineraryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ItineraryBuilder toBuilder() => ItineraryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Itinerary && flights == other.flights;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, flights.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Itinerary')..add('flights', flights))
        .toString();
  }
}

class ItineraryBuilder implements Builder<Itinerary, ItineraryBuilder> {
  _$Itinerary? _$v;

  ListBuilder<Flight>? _flights;
  ListBuilder<Flight> get flights => _$this._flights ??= ListBuilder<Flight>();
  set flights(ListBuilder<Flight>? flights) => _$this._flights = flights;

  ItineraryBuilder() {
    Itinerary._defaults(this);
  }

  ItineraryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _flights = $v.flights?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Itinerary other) {
    _$v = other as _$Itinerary;
  }

  @override
  void update(void Function(ItineraryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Itinerary build() => _build();

  _$Itinerary _build() {
    _$Itinerary _$result;
    try {
      _$result = _$v ??
          _$Itinerary._(
            flights: _flights?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'flights';
        _flights?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'Itinerary', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
