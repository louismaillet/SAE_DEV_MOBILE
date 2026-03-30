import 'dart:math' as math;
import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:my_api_client/my_api_client.dart';
import 'package:provider/provider.dart';

import '../viewmodel/bookmark_view_model.dart';

class ItineraryDetailPage extends StatelessWidget {
  final Itinerary itinerary;

  const ItineraryDetailPage({super.key, required this.itinerary});

  @override
  Widget build(BuildContext context) {
    final bookmarkVM = context.watch<BookmarkViewModel>();
    final isBookmarked = bookmarkVM.isBookmarked(itinerary);
    final flights = itinerary.flights?.toList() ?? <Flight>[];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text("Details de l'itineraire"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SummaryCard(flights: flights),
            const SizedBox(height: 16),
            _RouteMap(flights: flights),
            const SizedBox(height: 24),
            Text(
              'Vols',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            for (int i = 0; i < flights.length; i++) ...[
              _FlightCard(flight: flights[i], index: i),
              if (i < flights.length - 1)
                _LayoverIndicator(current: flights[i], next: flights[i + 1]),
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => bookmarkVM.toggleBookmark(itinerary),
        icon: Icon(isBookmarked ? Icons.bookmark : Icons.bookmark_border),
        label: Text(
          isBookmarked ? 'Retirer des favoris' : 'Ajouter aux favoris',
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Summary card
// ---------------------------------------------------------------------------

class _SummaryCard extends StatelessWidget {
  final List<Flight> flights;
  const _SummaryCard({required this.flights});

  String get _originLabel => flights.isNotEmpty
      ? (flights.first.departureAirport?.name ??
            flights.first.departureAirportId.toString())
      : '';

  String get _destinationLabel => flights.isNotEmpty
      ? (flights.last.arrivalAirport?.name ??
            flights.last.arrivalAirportId.toString())
      : '';

  int get _stopCount => flights.isEmpty ? 0 : flights.length - 1;

  Duration get _totalDuration {
    if (flights.isEmpty) return Duration.zero;
    return flights.last.scheduledArrivalAt.difference(
      flights.first.departureAt,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card.filled(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _originLabel,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Depart',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(
                    Icons.flight,
                    color: colorScheme.primary,
                    size: 28,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _destinationLabel,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.end,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Arrivee',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _InfoChip(
                  icon: Icons.connecting_airports,
                  label: '$_stopCount escale(s)',
                ),
                _InfoChip(
                  icon: Icons.schedule,
                  label: _formatDuration(_totalDuration),
                ),
                _InfoChip(
                  icon: Icons.airplanemode_active,
                  label: '${flights.length} vol(s)',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Route map – arcs between airports
// ---------------------------------------------------------------------------

class _RouteMap extends StatefulWidget {
  final List<Flight> flights;
  const _RouteMap({required this.flights});

  @override
  State<_RouteMap> createState() => _RouteMapState();
}

class _RouteMapState extends State<_RouteMap> {
  List<_Waypoint>? _waypoints;

  String get _baseUrl {
    if (kIsWeb) return 'http://localhost:5000';
    if (Platform.isAndroid) return 'http://10.0.2.2:5000';
    return 'http://localhost:5000';
  }

  late final AirportsApi _airportsApi = MyApiClient(
    dio: Dio(BaseOptions(baseUrl: _baseUrl)),
  ).getAirportsApi();

  @override
  void initState() {
    super.initState();
    _loadWaypoints();
  }

  @override
  void didUpdateWidget(covariant _RouteMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.flights != widget.flights) {
      _loadWaypoints();
    }
  }

  Future<void> _loadWaypoints() async {
    final waypoints = await _resolveWaypoints();
    if (!mounted) return;
    setState(() => _waypoints = waypoints);
  }

  /// Collect ordered [LatLng] waypoints from flights that carry airport coords.
  Future<List<_Waypoint>> _resolveWaypoints() async {
    final airportById = <int, Airport>{};

    Future<Airport?> getAirport(int id) async {
      if (airportById.containsKey(id)) return airportById[id];
      try {
        final response = await _airportsApi.getAirportResource(airportId: id);
        final airport = response.data;
        if (airport != null) {
          airportById[id] = airport;
        }
        return airport;
      } catch (_) {
        return null;
      }
    }

    final waypoints = <_Waypoint>[];
    for (final f in widget.flights) {
      final dep = f.departureAirport ?? await getAirport(f.departureAirportId);
      if (dep != null) {
        final pos = LatLng(dep.latitude.toDouble(), dep.longitude.toDouble());
        if (waypoints.isEmpty || waypoints.last.position != pos) {
          waypoints.add(_Waypoint(pos, dep.name));
        }
      }
    }
    // Append the last arrival
    if (widget.flights.isNotEmpty) {
      final lastFlight = widget.flights.last;
      final arr =
          lastFlight.arrivalAirport ??
          await getAirport(lastFlight.arrivalAirportId);
      if (arr != null) {
        final pos = LatLng(arr.latitude.toDouble(), arr.longitude.toDouble());
        if (waypoints.isEmpty || waypoints.last.position != pos) {
          waypoints.add(_Waypoint(pos, arr.name));
        }
      }
    }
    return waypoints;
  }

  /// Bézier arc whose curvature direction matches the great-circle path.
  ///
  /// 1. Compute the true great-circle midpoint (3-D normalised average).
  /// 2. Measure how far it deviates from the straight (Mercator) midpoint.
  /// 3. Amplify that offset so the arc is always visible, but never
  ///    reduce natural curvature for long-haul routes.
  static List<LatLng> _arc(LatLng a, LatLng b, {int segments = 50}) {
    final chord = math.sqrt(
      math.pow(b.latitude - a.latitude, 2) +
          math.pow(b.longitude - a.longitude, 2),
    );
    if (chord < 1e-10) return [a, b];

    // ── Straight midpoint ──────────────────────────────────────────
    final sLat = (a.latitude + b.latitude) / 2;
    final sLng = (a.longitude + b.longitude) / 2;

    // ── Great-circle midpoint via 3-D cartesian average ────────────
    final lat1 = a.latitude * math.pi / 180;
    final lon1 = a.longitude * math.pi / 180;
    final lat2 = b.latitude * math.pi / 180;
    final lon2 = b.longitude * math.pi / 180;

    final mx =
        (math.cos(lat1) * math.cos(lon1) + math.cos(lat2) * math.cos(lon2)) / 2;
    final my =
        (math.cos(lat1) * math.sin(lon1) + math.cos(lat2) * math.sin(lon2)) / 2;
    final mz = (math.sin(lat1) + math.sin(lat2)) / 2;
    final norm = math.sqrt(mx * mx + my * my + mz * mz);
    if (norm < 1e-10) return [a, b]; // near-antipodal

    final gcLat = math.asin((mz / norm).clamp(-1.0, 1.0)) * 180 / math.pi;
    final gcLng = math.atan2(my / norm, mx / norm) * 180 / math.pi;

    // ── Offset direction (GC midpoint – straight midpoint) ─────────
    final dLat = gcLat - sLat;
    final dLng = gcLng - sLng;
    final gcDev = math.sqrt(dLat * dLat + dLng * dLng);

    // Target visible curvature: 15 % of chord length
    final target = chord * 0.15;

    double ctrlLat, ctrlLng;
    if (gcDev > 1e-6) {
      // Scale up so the arc is always visible, never reduce natural GC
      final scale = math.max(1.0, target / gcDev);
      ctrlLat = sLat + dLat * scale;
      ctrlLng = sLng + dLng * scale;
    } else {
      // Degenerate (equatorial E-W or very short): nudge poleward
      ctrlLat = sLat + (sLat >= 0 ? target : -target);
      ctrlLng = sLng;
    }

    return List.generate(segments + 1, (i) {
      final t = i / segments;
      final u = 1 - t;
      return LatLng(
        u * u * a.latitude + 2 * u * t * ctrlLat + t * t * b.latitude,
        u * u * a.longitude + 2 * u * t * ctrlLng + t * t * b.longitude,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final waypoints = _waypoints;
    if (waypoints == null) {
      return const Card.outlined(
        child: SizedBox(
          height: 220,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    if (waypoints.length < 2) return const SizedBox.shrink();

    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Build arcs
    final polylines = <Polyline>[];
    for (int i = 0; i < waypoints.length - 1; i++) {
      polylines.add(
        Polyline(
          points: _arc(waypoints[i].position, waypoints[i + 1].position),
          strokeWidth: 3,
          color: colorScheme.primary,
        ),
      );
    }

    // Build markers
    final markers = <Marker>[];
    for (int i = 0; i < waypoints.length; i++) {
      final wp = waypoints[i];
      final isEndpoint = i == 0 || i == waypoints.length - 1;
      markers.add(
        Marker(
          point: wp.position,
          width: isEndpoint ? 36 : 28,
          height: isEndpoint ? 36 : 28,
          child: _AirportPin(
            label: wp.label,
            isPrimary: isEndpoint,
            colorScheme: colorScheme,
          ),
        ),
      );
    }

    // Compute bounds with padding
    final bounds = LatLngBounds.fromPoints(
      waypoints.map((w) => w.position).toList(),
    );

    return Card.outlined(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 220,
        child: FlutterMap(
          options: MapOptions(
            initialCameraFit: CameraFit.bounds(
              bounds: bounds,
              padding: const EdgeInsets.all(40),
            ),
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.none,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: isDark
                  ? 'https://a.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png'
                  : 'https://a.basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.app',
            ),
            PolylineLayer(polylines: polylines),
            MarkerLayer(markers: markers),
          ],
        ),
      ),
    );
  }
}

class _Waypoint {
  final LatLng position;
  final String label;
  const _Waypoint(this.position, this.label);
}

class _AirportPin extends StatelessWidget {
  const _AirportPin({
    required this.label,
    required this.isPrimary,
    required this.colorScheme,
  });

  final String label;
  final bool isPrimary;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Container(
        decoration: BoxDecoration(
          color: isPrimary ? colorScheme.primary : colorScheme.tertiary,
          shape: BoxShape.circle,
          border: Border.all(color: colorScheme.surface, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          Icons.flight,
          size: isPrimary ? 18 : 14,
          color: isPrimary ? colorScheme.onPrimary : colorScheme.onTertiary,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Flight card
// ---------------------------------------------------------------------------

class _FlightCard extends StatelessWidget {
  final Flight flight;
  final int index;
  const _FlightCard({required this.flight, required this.index});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final departureLabel =
        flight.departureAirport?.name ?? flight.departureAirportId.toString();
    final arrivalLabel =
        flight.arrivalAirport?.name ?? flight.arrivalAirportId.toString();
    final duration = flight.scheduledArrivalAt.difference(flight.departureAt);

    return Card.outlined(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Flight header
            Row(
              children: [
                Icon(
                  Icons.flight_takeoff,
                  color: colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Vol ${flight.number}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _formatDuration(duration),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Departure
            _StopRow(
              icon: Icons.radio_button_checked,
              iconColor: colorScheme.primary,
              label: departureLabel,
              terminal: flight.departureTerminal,
              time: _formatDateTime(flight.departureAt),
            ),

            // Connector line
            Padding(
              padding: const EdgeInsets.only(left: 11),
              child: Container(
                width: 2,
                height: 24,
                color: colorScheme.outlineVariant,
              ),
            ),

            // Arrival
            _StopRow(
              icon: Icons.radio_button_checked,
              iconColor: colorScheme.tertiary,
              label: arrivalLabel,
              terminal: flight.arrivalTerminal,
              time: _formatDateTime(flight.scheduledArrivalAt),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// A row showing a departure or arrival stop
// ---------------------------------------------------------------------------

class _StopRow extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String terminal;
  final String time;

  const _StopRow({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.terminal,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Row(
      children: [
        Icon(icon, size: 24, color: iconColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (terminal.isNotEmpty)
                Text(
                  'Terminal $terminal',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        Text(
          time,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Layover indicator between two flights
// ---------------------------------------------------------------------------

class _LayoverIndicator extends StatelessWidget {
  final Flight current;
  final Flight next;
  const _LayoverIndicator({required this.current, required this.next});

  @override
  Widget build(BuildContext context) {
    final layover = next.departureAt.difference(current.scheduledArrivalAt);
    final arrivalLabel =
        current.arrivalAirport?.name ?? current.arrivalAirportId.toString();
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.schedule, size: 16, color: colorScheme.tertiary),
          const SizedBox(width: 6),
          Text(
            'Escale : ${_formatDuration(layover)} - $arrivalLabel',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.tertiary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Small info chip
// ---------------------------------------------------------------------------

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: colorScheme.onSurfaceVariant),
        const SizedBox(width: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

String _formatDateTime(DateTime dt) {
  final day = dt.day.toString().padLeft(2, '0');
  final month = dt.month.toString().padLeft(2, '0');
  final hour = dt.hour.toString().padLeft(2, '0');
  final minute = dt.minute.toString().padLeft(2, '0');
  return '$day/$month/${dt.year} $hour:$minute';
}

String _formatDuration(Duration d) {
  final hours = d.inHours;
  final minutes = d.inMinutes.remainder(60).abs();
  return '${hours}h${minutes.toString().padLeft(2, '0')}';
}
