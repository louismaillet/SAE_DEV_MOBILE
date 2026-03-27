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
const double _snapExpanded = 1;

class AirportsMap extends StatefulWidget {
  const AirportsMap({super.key});

  @override
  State<AirportsMap> createState() => _AirportsMapState();
}

class _AirportsMapState extends State<AirportsMap>
    with TickerProviderStateMixin {
  static const _sheetAnimationDuration = Duration(milliseconds: 500);
  static const _mapCenterAnimationDuration = Duration(milliseconds: 1200);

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
  bool _hasShownSheetOnce = false;
  bool _isSheetExpanded = false;

  final _mapController = MapController();
  final _sheetController = DraggableScrollableController();
  late final AnimationController _sheetAnimationController;
  late final Animation<Offset> _sheetSlideAnimation;
  AnimationController? _mapCenterAnimationController;
  Size _mapViewportSize = Size.zero;

  LatLng _initialPosition = const LatLng(46.2276, 2.2137);

  @override
  void initState() {
    super.initState();
    _sheetAnimationController = AnimationController(
      vsync: this,
      duration: _sheetAnimationDuration,
    );
    _sheetSlideAnimation =
        Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _sheetAnimationController,
            curve: Curves.easeOutCubic,
          ),
        );
    _initializeData();
  }

  @override
  void dispose() {
    _mapCenterAnimationController?.dispose();
    _sheetAnimationController.dispose();
    _sheetController.dispose();
    super.dispose();
  }

  void _animateMapCenter(LatLng targetCenter) {
    _mapCenterAnimationController?.dispose();

    final camera = _mapController.camera;
    final startCenter = camera.center;
    final currentZoom = camera.zoom;
    if (startCenter.latitude == targetCenter.latitude &&
        startCenter.longitude == targetCenter.longitude) {
      _mapController.move(targetCenter, currentZoom);
      return;
    }

    final screenCenter = Offset(
      _mapViewportSize.width / 2,
      _mapViewportSize.height / 2,
    );
    final desiredOffset = Offset(
      screenCenter.dx,
      (_mapViewportSize.height * (1 - _snapCollapsed)) / 2,
    );
    final delta = desiredOffset - screenCenter;
    final targetProjected = camera.projectAtZoom(targetCenter, currentZoom);
    final finalCenter = camera.unprojectAtZoom(
      targetProjected - delta,
      currentZoom,
    );

    final animationController = AnimationController(
      vsync: this,
      duration: _mapCenterAnimationDuration,
    );
    final animation = CurvedAnimation(
      parent: animationController,
      curve: Curves.easeInOutCubic,
    );

    _mapCenterAnimationController = animationController;

    animationController.addListener(() {
      final t = animation.value;
      final lat =
          startCenter.latitude +
          ((finalCenter.latitude - startCenter.latitude) * t);
      final lng =
          startCenter.longitude +
          ((finalCenter.longitude - startCenter.longitude) * t);
      _mapController.move(LatLng(lat, lng), currentZoom);
    });

    animationController.forward().whenCompleteOrCancel(() {
      _mapController.move(finalCenter, currentZoom);
      if (_mapCenterAnimationController == animationController) {
        _mapCenterAnimationController = null;
      }
      animationController.dispose();
    });
  }

  void _showAirportDetails(Airport airport, {bool moveMap = false}) {
    final shouldAnimate = !_hasShownSheetOnce;

    setState(() {
      _selectedAirport = airport;
      if (shouldAnimate) {
        _hasShownSheetOnce = true;
      }
    });

    if (shouldAnimate) {
      _sheetAnimationController.value = 0;
      _sheetAnimationController.forward();
    } else {
      _sheetAnimationController.value = 1;
    }

    if (moveMap) {
      final targetCenter = LatLng(
        airport.coordinateX?.toDouble() ?? 0.0,
        airport.coordinateY?.toDouble() ?? 0.0,
      );
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _animateMapCenter(targetCenter);
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_sheetController.isAttached) return;
      _sheetController.animateTo(
        _snapCollapsed,
        duration: _sheetAnimationDuration,
        curve: Curves.easeOut,
      );
    });
  }

  void _selectAirportFromSearch(Airport airport) {
    _showAirportDetails(airport, moveMap: true);
  }

  void _clearSelectedAirport() {
    if (_selectedAirport == null) return;

    _sheetAnimationController.reverse().then((_) {
      if (!mounted) return;
      setState(() {
        _selectedAirport = null;
        _isSheetExpanded = false;
      });
    });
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
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Erreur API : $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _determinePosition() async {
    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }
    if (perm == LocationPermission.whileInUse ||
        perm == LocationPermission.always) {
      try {
        final pos = await Geolocator.getCurrentPosition();
        if (mounted) {
          setState(() {
            _initialPosition = LatLng(pos.latitude, pos.longitude);
          });
        }
      } catch (e) {
        debugPrint('Erreur de localisation : $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        _mapViewportSize = constraints.biggest;
        return Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(
                initialCenter: _initialPosition,
                initialZoom: 6.0,
                interactionOptions: InteractionOptions(
                  flags: InteractiveFlag.drag | InteractiveFlag.flingAnimation,
                  keyboardOptions: const KeyboardOptions(
                    enableArrowKeysPanning: true,
                    enableRFZooming: false,
                  ),
                ),
              ),
              children: [
                TileLayer(
                  urlTemplate: isDark
                      ? 'https://a.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png'
                      : 'https://a.basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png',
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
                        onTap: () =>
                            _showAirportDetails(airport, moveMap: true),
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
                hintText: 'Rechercher des aéroports...',
                selectedAirport: _selectedAirport,
                onClear: _clearSelectedAirport,
                onSelected: _selectAirportFromSearch,
              ),
            ),

            if (_selectedAirport != null)
              SlideTransition(
                position: _sheetSlideAnimation,
                child: NotificationListener<DraggableScrollableNotification>(
                  onNotification: (notification) {
                    final isExpanded =
                        notification.extent >= (_snapExpanded - 0.01);
                    if (isExpanded != _isSheetExpanded && mounted) {
                      setState(() {
                        _isSheetExpanded = isExpanded;
                      });
                    }
                    return false;
                  },
                  child: DraggableScrollableSheet(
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
                          .where(
                            (f) => f.arrivalAirportId == _selectedAirport!.id,
                          )
                          .length;
                      final related =
                          _flights
                              .where(
                                (f) =>
                                    f.departureAirportId ==
                                        _selectedAirport!.id ||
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
                        isExpanded: _isSheetExpanded,
                      );
                    },
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

// ─── Sous-widgets ────────────────────────────────────────────────────────────

class _AirportSheet extends StatelessWidget {
  final ScrollController scrollController;
  final Airport airport;
  final int departureCount;
  final int arrivalCount;
  final List<Flight> relatedFlights;
  final List<Airport> airports;
  final bool isExpanded;

  const _AirportSheet({
    required this.scrollController,
    required this.airport,
    required this.departureCount,
    required this.arrivalCount,
    required this.relatedFlights,
    required this.airports,
    required this.isExpanded,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: isExpanded
            ? BorderRadius.zero
            : const BorderRadius.vertical(top: Radius.circular(24)),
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
                        label: 'DÉPARTS',
                        value: departureCount.toString(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        icon: Icons.flight_land,
                        label: 'ARRIVÉES',
                        value: arrivalCount.toString(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Vols programmés',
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
                        'Aucun vol trouvé',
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
                      'Vol ${flight.number}',
                      style: textTheme.labelLarge?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${isDep ? 'Vers' : 'Depuis'} ${otherAirport.city}',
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
