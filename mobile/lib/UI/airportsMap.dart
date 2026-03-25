import 'package:flutter/material.dart';
import 'package:my_api_client/my_api_client.dart';
import 'package:dio/dio.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

const _navy = Color(0xFF0D1B6E);
const _navyMid = Color(0xFF1A2FA8);
const _gold = Color(0xFFF5A623);
const _surface = Color(0xFFF4F5F9);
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
  List<Airport> _filteredAirports = [];
  List<Flight> _flights = [];
  bool _isLoading = true;
  Airport? _selectedAirport;

  final _searchController = TextEditingController();
  bool _showSuggestions = false;
  final _mapController = MapController();
  final _sheetController = DraggableScrollableController();

  LatLng _initialPosition = const LatLng(46.2276, 2.2137);

  @override
  void initState() {
    super.initState();
    _initializeData();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _sheetController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final q = _searchController.text.trim().toLowerCase();
    setState(() {
      if (q.isEmpty) {
        _filteredAirports = [];
        _showSuggestions = false;
      } else {
        _filteredAirports = _airports
            .where(
              (a) =>
                  a.name.toLowerCase().contains(q) ||
                  a.city.toLowerCase().contains(q),
            )
            .take(6)
            .toList();
        _showSuggestions = _filteredAirports.isNotEmpty;
      }
    });
  }

  void _selectAirportFromSearch(Airport airport) {
    setState(() {
      _selectedAirport = airport;
      _showSuggestions = false;
    });
    _searchController.clear();
    FocusScope.of(context).unfocus();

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
      return const Center(child: CircularProgressIndicator(color: _navy));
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
              child: _SearchBar(
                controller: _searchController,
                showSuggestions: _showSuggestions,
                filteredAirports: _filteredAirports,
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
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 20,
            offset: Offset(0, -4),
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
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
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
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'VFR',
                          style: TextStyle(
                            color: _gold,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          'Conditions',
                          style: TextStyle(color: _gold, fontSize: 11),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  airport.name,
                  style: const TextStyle(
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
                const Text(
                  'Scheduled Flights',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                if (relatedFlights.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Center(child: Text('No flights found')),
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

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final bool showSuggestions;
  final List<Airport> filteredAirports;
  final ValueChanged<Airport> onSelected;

  const _SearchBar({
    required this.controller,
    required this.showSuggestions,
    required this.filteredAirports,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 46,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            decoration: InputDecoration(
              hintText: 'Search airports...',
              prefixIcon: const Icon(Icons.search, size: 20),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),
        if (showSuggestions)
          Container(
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 10),
              ],
            ),
            child: Column(
              children: filteredAirports
                  .map(
                    (a) => ListTile(
                      title: Text(
                        a.name,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        '${a.city}, ${a.country}',
                        style: const TextStyle(fontSize: 11),
                      ),
                      onTap: () => onSelected(a),
                    ),
                  )
                  .toList(),
            ),
          ),
      ],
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
    final isDep = flight.departureAirportId == originId;
    final otherAirport = airports.firstWhere(
      (a) =>
          a.id == (isDep ? flight.arrivalAirportId : flight.departureAirportId),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            isDep ? Icons.flight_takeoff : Icons.flight_land,
            color: _navy,
            size: 18,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Flight ${flight.number}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                Text(
                  '${isDep ? 'To' : 'From'} ${otherAirport.city}',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ),
          Text(
            '${flight.departureAt.hour}:${flight.departureAt.minute.toString().padLeft(2, '0')}',
            style: const TextStyle(fontWeight: FontWeight.bold, color: _navy),
          ),
        ],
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
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: _navy, size: 20),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SelectedMarker extends StatelessWidget {
  final String label;
  const _SelectedMarker({required this.label});
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.location_on, color: _navy, size: 30),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(4),
            boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: _navy,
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
    return const Icon(Icons.fiber_manual_record, color: _navyMid, size: 14);
  }
}

class _Badge extends StatelessWidget {
  final String label;
  const _Badge({required this.label});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: _navy,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
