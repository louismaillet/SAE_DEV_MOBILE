// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'flight.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Flight extends Flight {
  @override
  final int airlineId;
  @override
  final String number;
  @override
  final DateTime departureAt;
  @override
  final int departureAirportId;
  @override
  final String departureTerminal;
  @override
  final int arrivalAirportId;
  @override
  final String arrivalTerminal;
  @override
  final DateTime scheduledArrivalAt;
  @override
  final AirportEmbedded? departureAirport;
  @override
  final AirportEmbedded? arrivalAirport;

  factory _$Flight([void Function(FlightBuilder)? updates]) =>
      (FlightBuilder()..update(updates))._build();

  _$Flight._(
      {required this.airlineId,
      required this.number,
      required this.departureAt,
      required this.departureAirportId,
      required this.departureTerminal,
      required this.arrivalAirportId,
      required this.arrivalTerminal,
      required this.scheduledArrivalAt,
      this.departureAirport,
      this.arrivalAirport})
      : super._();
  @override
  Flight rebuild(void Function(FlightBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FlightBuilder toBuilder() => FlightBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Flight &&
        airlineId == other.airlineId &&
        number == other.number &&
        departureAt == other.departureAt &&
        departureAirportId == other.departureAirportId &&
        departureTerminal == other.departureTerminal &&
        arrivalAirportId == other.arrivalAirportId &&
        arrivalTerminal == other.arrivalTerminal &&
        scheduledArrivalAt == other.scheduledArrivalAt &&
        departureAirport == other.departureAirport &&
        arrivalAirport == other.arrivalAirport;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, airlineId.hashCode);
    _$hash = $jc(_$hash, number.hashCode);
    _$hash = $jc(_$hash, departureAt.hashCode);
    _$hash = $jc(_$hash, departureAirportId.hashCode);
    _$hash = $jc(_$hash, departureTerminal.hashCode);
    _$hash = $jc(_$hash, arrivalAirportId.hashCode);
    _$hash = $jc(_$hash, arrivalTerminal.hashCode);
    _$hash = $jc(_$hash, scheduledArrivalAt.hashCode);
    _$hash = $jc(_$hash, departureAirport.hashCode);
    _$hash = $jc(_$hash, arrivalAirport.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Flight')
          ..add('airlineId', airlineId)
          ..add('number', number)
          ..add('departureAt', departureAt)
          ..add('departureAirportId', departureAirportId)
          ..add('departureTerminal', departureTerminal)
          ..add('arrivalAirportId', arrivalAirportId)
          ..add('arrivalTerminal', arrivalTerminal)
          ..add('scheduledArrivalAt', scheduledArrivalAt)
          ..add('departureAirport', departureAirport)
          ..add('arrivalAirport', arrivalAirport))
        .toString();
  }
}

class FlightBuilder implements Builder<Flight, FlightBuilder> {
  _$Flight? _$v;

  int? _airlineId;
  int? get airlineId => _$this._airlineId;
  set airlineId(int? airlineId) => _$this._airlineId = airlineId;

  String? _number;
  String? get number => _$this._number;
  set number(String? number) => _$this._number = number;

  DateTime? _departureAt;
  DateTime? get departureAt => _$this._departureAt;
  set departureAt(DateTime? departureAt) => _$this._departureAt = departureAt;

  int? _departureAirportId;
  int? get departureAirportId => _$this._departureAirportId;
  set departureAirportId(int? departureAirportId) =>
      _$this._departureAirportId = departureAirportId;

  String? _departureTerminal;
  String? get departureTerminal => _$this._departureTerminal;
  set departureTerminal(String? departureTerminal) =>
      _$this._departureTerminal = departureTerminal;

  int? _arrivalAirportId;
  int? get arrivalAirportId => _$this._arrivalAirportId;
  set arrivalAirportId(int? arrivalAirportId) =>
      _$this._arrivalAirportId = arrivalAirportId;

  String? _arrivalTerminal;
  String? get arrivalTerminal => _$this._arrivalTerminal;
  set arrivalTerminal(String? arrivalTerminal) =>
      _$this._arrivalTerminal = arrivalTerminal;

  DateTime? _scheduledArrivalAt;
  DateTime? get scheduledArrivalAt => _$this._scheduledArrivalAt;
  set scheduledArrivalAt(DateTime? scheduledArrivalAt) =>
      _$this._scheduledArrivalAt = scheduledArrivalAt;

  AirportEmbeddedBuilder? _departureAirport;
  AirportEmbeddedBuilder get departureAirport =>
      _$this._departureAirport ??= AirportEmbeddedBuilder();
  set departureAirport(AirportEmbeddedBuilder? departureAirport) =>
      _$this._departureAirport = departureAirport;

  AirportEmbeddedBuilder? _arrivalAirport;
  AirportEmbeddedBuilder get arrivalAirport =>
      _$this._arrivalAirport ??= AirportEmbeddedBuilder();
  set arrivalAirport(AirportEmbeddedBuilder? arrivalAirport) =>
      _$this._arrivalAirport = arrivalAirport;

  FlightBuilder() {
    Flight._defaults(this);
  }

  FlightBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _airlineId = $v.airlineId;
      _number = $v.number;
      _departureAt = $v.departureAt;
      _departureAirportId = $v.departureAirportId;
      _departureTerminal = $v.departureTerminal;
      _arrivalAirportId = $v.arrivalAirportId;
      _arrivalTerminal = $v.arrivalTerminal;
      _scheduledArrivalAt = $v.scheduledArrivalAt;
      _departureAirport = $v.departureAirport?.toBuilder();
      _arrivalAirport = $v.arrivalAirport?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Flight other) {
    _$v = other as _$Flight;
  }

  @override
  void update(void Function(FlightBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Flight build() => _build();

  _$Flight _build() {
    _$Flight _$result;
    try {
      _$result = _$v ??
          _$Flight._(
            airlineId: BuiltValueNullFieldError.checkNotNull(
                airlineId, r'Flight', 'airlineId'),
            number: BuiltValueNullFieldError.checkNotNull(
                number, r'Flight', 'number'),
            departureAt: BuiltValueNullFieldError.checkNotNull(
                departureAt, r'Flight', 'departureAt'),
            departureAirportId: BuiltValueNullFieldError.checkNotNull(
                departureAirportId, r'Flight', 'departureAirportId'),
            departureTerminal: BuiltValueNullFieldError.checkNotNull(
                departureTerminal, r'Flight', 'departureTerminal'),
            arrivalAirportId: BuiltValueNullFieldError.checkNotNull(
                arrivalAirportId, r'Flight', 'arrivalAirportId'),
            arrivalTerminal: BuiltValueNullFieldError.checkNotNull(
                arrivalTerminal, r'Flight', 'arrivalTerminal'),
            scheduledArrivalAt: BuiltValueNullFieldError.checkNotNull(
                scheduledArrivalAt, r'Flight', 'scheduledArrivalAt'),
            departureAirport: _departureAirport?.build(),
            arrivalAirport: _arrivalAirport?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'departureAirport';
        _departureAirport?.build();
        _$failedField = 'arrivalAirport';
        _arrivalAirport?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'Flight', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
