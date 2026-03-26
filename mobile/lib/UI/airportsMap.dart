import 'package:flutter/material.dart';
import 'package:my_api_client/my_api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'widgets/airport_search_field.dart';

const double _snapCollapsed = 0.32;
const double _snapExpanded = 0.72;

class AirportsMap extends StatefulWidget {
  const AirportsMap({super.key});

  @override
  State<AirportsMap> createState() => _AirportsMapState();
}

class _AirportsMapState extends State<AirportsMap> {
  String get _baseUrl {
    if (kIsWeb) return 'http://localhost:5000';
    if (Platform.isAndroid) return 'http://10.0.2.2:5000';
    return 'http://localhost:5000';
  }

  late final _airportsApi = MyApiClient(
    dio: Dio(BaseOptions(baseUrl: _baseUrl)),
  ).getAirportsApi();

  late final _flightsApi = MyApiClient(
    dio: Dio(BaseOptions(baseUrl: _baseUrl)),
  ).getFlightsApi();

  List<Airport> _airports = [];
  List<Flight> _flights = [];
  bool _isLoading = true;
  Airport? _selectedAirport;

  final _mapController = MapController();
  final _sheetController = DraggableScrollableController();

  LatLng _initialPosition = const LatLng(46.2276, 2.2137);

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  @override
  void dispose() {
    _sheetController.dispose();
    super.dispose();
  }

  void _selectAirportFromSearch(Airport airport) {
    setState(() {
      _selectedAirport = airport;
    });

    _mapController.move(
      LatLng(
        airport.coordinateX?.toDouble() ?? 0.0,
        airport.coordinateY?.toDouble() ?? 0.0,
      ),
      9.0,
    );

    _sheetController.animateTo(
      _snapCollapsed,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }

  Future<void> _initializeData() async {
    await _determinePosition();
    try {
      final airportResponse = await _airportsApi.getAirportListResource();
      final flightResponse = await _flightsApi.getFlightListResource();

      if (mounted) {
        setState(() {
          _airports = airportResponse.data?.items?.toList() ?? [];
          _flights = flightResponse.data?.items?.toList() ?? [];
          if (_airports.isNotEmpty) _selectedAirport = _airports.first;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('API Error: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _determinePosition() async {
    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied)
      perm = await Geolocator.requestPermission();
    if (perm == LocationPermission.whileInUse ||
        perm == LocationPermission.always) {
      try {
        final pos = await Geolocator.getCurrentPosition();
        if (mounted)
          setState(
            () => _initialPosition = LatLng(pos.latitude, pos.longitude),
          );
      } catch (e) {
        debugPrint('Location Error: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _initialPosition,
                initialZoom: 6.0,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.example.app',
                ),
                MarkerLayer(
                  markers: _airports.map((airport) {
                    final isSelected = airport.id == _selectedAirport?.id;
                    return Marker(
                      point: LatLng(
                        airport.coordinateX?.toDouble() ?? 0.0,
                        airport.coordinateY?.toDouble() ?? 0.0,
                      ),
                      width: isSelected ? 80 : 50,
                      height: isSelected ? 80 : 50,
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedAirport = airport),
                        child: isSelected
                            ? _SelectedMarker(label: airport.city)
                            : _SimpleMarker(label: airport.city),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),

            Positioned(
              top: 16,
              left: 16,
              right: 16,
              child: AirportSearchField(
                api: _airportsApi,
                hintText: 'Search airports...',
                clearOnSelect: true,
                onSelected: _selectAirportFromSearch,
              ),
            ),

            if (_selectedAirport != null)
              DraggableScrollableSheet(
                controller: _sheetController,
                initialChildSize: _snapCollapsed,
                minChildSize: _snapCollapsed,
                maxChildSize: _snapExpanded,
                snap: true,
                snapSizes: const [_snapCollapsed, _snapExpanded],
                builder: (context, scrollController) {
                  final depCount = _flights
                      .where(
                        (f) => f.departureAirportId == _selectedAirport!.id,
                      )
                      .length;
                  final arrCount = _flights
                      .where((f) => f.arrivalAirportId == _selectedAirport!.id)
                      .length;
                  final related =
                      _flights
                          .where(
                            (f) =>
                                f.departureAirportId == _selectedAirport!.id ||
                                f.arrivalAirportId == _selectedAirport!.id,
                          )
                          .toList()
                        ..sort(
                          (a, b) => a.departureAt.compareTo(b.departureAt),
                        );

                  return _AirportSheet(
                    scrollController: scrollController,
                    airport: _selectedAirport!,
                    departureCount: depCount,
                    arrivalCount: arrCount,
                    relatedFlights: related,
                    airports: _airports,
                  );
                },
              ),
          ],
        );
      },
    );
  }
}

// ─── Sub-widgets ─────────────────────────────────────────────────────────────

class _AirportSheet extends StatelessWidget {
  final ScrollController scrollController;
  final Airport airport;
  final int departureCount;
  final int arrivalCount;
  final List<Flight> relatedFlights;
  final List<Airport> airports;

  const _AirportSheet({
    required this.scrollController,
    required this.airport,
    required this.departureCount,
    required this.arrivalCount,
    required this.relatedFlights,
    required this.airports,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: ListView(
        controller: scrollController,
        padding: EdgeInsets.zero,
        physics: const ClampingScrollPhysics(),
        children: [
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 16),
              width: 32,
              height: 4,
              decoration: BoxDecoration(
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _Badge(label: airport.country.toUpperCase()),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        airport.city,
                        style: textTheme.bodyLarge?.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'VFR',
                          style: textTheme.labelMedium?.copyWith(
                            fontSize: 13,
                            color: colorScheme.tertiary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          'Conditions',
                          style: textTheme.bodySmall?.copyWith(
                            fontSize: 11,
                            color: colorScheme.tertiary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  airport.name,
                  style: textTheme.headlineSmall?.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        icon: Icons.flight_takeoff,
                        label: 'DEPARTURES',
                        value: departureCount.toString(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.flight_land,
                        label: 'ARRIVALS',
                        value: arrivalCount.toString(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Scheduled Flights',
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                if (relatedFlights.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Center(
                      child: Text(
                        'No flights found',
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                else
                  ...relatedFlights.map(
                    (f) => _FlightRow(
                      flight: f,
                      airports: airports,
                      originId: airport.id,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FlightRow extends StatelessWidget {
  final Flight flight;
  final List<Airport> airports;
  final int? originId;

  const _FlightRow({
    required this.flight,
    required this.airports,
    required this.originId,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final isDep = flight.departureAirportId == originId;
    final otherAirport = airports.firstWhere(
      (a) =>
          a.id == (isDep ? flight.arrivalAirportId : flight.departureAirportId),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card.filled(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Icon(
                isDep ? Icons.flight_takeoff : Icons.flight_land,
                color: colorScheme.primary,
                size: 18,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Flight ${flight.number}',
                      style: textTheme.labelLarge?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${isDep ? 'To' : 'From'} ${otherAirport.city}',
                      style: textTheme.bodySmall?.copyWith(
                        fontSize: 11,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${flight.departureAt.hour}:${flight.departureAt.minute.toString().padLeft(2, '0')}',
                style: textTheme.labelLarge?.copyWith(
                  fontSize: 13,
                  color: colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card.filled(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icon, color: colorScheme.primary, size: 20),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: textTheme.labelSmall?.copyWith(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  value,
                  style: textTheme.titleMedium?.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectedMarker extends StatelessWidget {
  final String label;
  const _SelectedMarker({required this.label});
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        Icon(Icons.location_on, color: colorScheme.primary, size: 30),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(4),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: 0.15),
                blurRadius: 4,
              ),
            ],
          ),
          child: Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
        ),
      ],
    );
  }
}

class _SimpleMarker extends StatelessWidget {
  final String label;
  const _SimpleMarker({required this.label});
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Icon(
      Icons.fiber_manual_record,
      color: colorScheme.primary,
      size: 14,
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  const _Badge({required this.label});
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: colorScheme.primary,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: textTheme.labelSmall?.copyWith(
          fontSize: 9,
          color: colorScheme.onPrimary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
