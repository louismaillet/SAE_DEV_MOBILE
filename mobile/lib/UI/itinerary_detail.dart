import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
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
