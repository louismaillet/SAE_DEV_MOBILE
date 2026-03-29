import 'package:flutter/material.dart';
import 'package:my_api_client/my_api_client.dart';

/// A Material 3 itinerary card shared between search results and bookmarks.
///
/// Displays an at-a-glance summary: origin/destination, flight segments,
/// stop count, total duration and a bookmark action.
class ItineraryCard extends StatelessWidget {
  const ItineraryCard({
    super.key,
    required this.itinerary,
    required this.isBookmarked,
    required this.onBookmarkToggle,
    this.onTap,
  });

  final Itinerary itinerary;
  final bool isBookmarked;
  final VoidCallback onBookmarkToggle;
  final VoidCallback? onTap;

  // ── Derived data ─────────────────────────────────────────────────────────

  List<Flight> get _flights => itinerary.flights?.toList() ?? [];

  String get _originName {
    final f = _flights;
    if (f.isEmpty) return '\u2014';
    return f.first.departureAirport?.name ??
        f.first.departureAirportId.toString();
  }

  String get _originCity {
    final f = _flights;
    if (f.isEmpty) return '';
    return f.first.departureAirport?.city ?? '';
  }

  String get _destinationName {
    final f = _flights;
    if (f.isEmpty) return '\u2014';
    return f.last.arrivalAirport?.name ?? f.last.arrivalAirportId.toString();
  }

  String get _destinationCity {
    final f = _flights;
    if (f.isEmpty) return '';
    return f.last.arrivalAirport?.city ?? '';
  }

  int get _stopCount => _flights.isEmpty ? 0 : _flights.length - 1;

  Duration get _totalDuration {
    final f = _flights;
    if (f.isEmpty) return Duration.zero;
    return f.last.scheduledArrivalAt.difference(f.first.departureAt);
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  static String _fmtDuration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).abs();
    return '${h}h${m.toString().padLeft(2, '0')}';
  }

  static String _fmtTime(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  // ── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final flights = _flights;

    return Card.outlined(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Route header ────────────────────────────────────────
              Row(
                children: [
                  // Origin
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _originName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (_originCity.isNotEmpty)
                          Text(
                            _originCity,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),

                  // Flight icon + line
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      children: [
                        Icon(Icons.flight, color: cs.primary, size: 22),
                        const SizedBox(height: 2),
                        SizedBox(
                          width: 36,
                          child: Divider(
                            height: 1,
                            thickness: 1,
                            color: cs.outlineVariant,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Destination
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _destinationName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.end,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (_destinationCity.isNotEmpty)
                          Text(
                            _destinationCity,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: cs.onSurfaceVariant,
                            ),
                            textAlign: TextAlign.end,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),

                  // Bookmark button (top-right)
                  IconButton(
                    icon: Icon(
                      isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                      color: isBookmarked ? cs.primary : cs.onSurfaceVariant,
                    ),
                    tooltip: isBookmarked
                        ? 'Retirer des favoris'
                        : 'Ajouter aux favoris',
                    onPressed: onBookmarkToggle,
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),

              const SizedBox(height: 12),
              Divider(height: 1, color: cs.outlineVariant),
              const SizedBox(height: 12),

              // ── Flight segments ─────────────────────────────────────
              for (final f in flights)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Icon(Icons.flight_takeoff, size: 14, color: cs.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Vol ${f.number} : '
                          '${f.departureAirport?.name ?? f.departureAirportId} '
                          '\u2192 '
                          '${f.arrivalAirport?.name ?? f.arrivalAirportId}',
                          style: theme.textTheme.bodySmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${_fmtTime(f.departureAt)} \u2013 ${_fmtTime(f.scheduledArrivalAt)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 4),

              // ── Info chips ──────────────────────────────────────────
              Row(
                children: [
                  _InfoChip(
                    icon: Icons.connecting_airports,
                    label: '$_stopCount escale(s)',
                  ),
                  const SizedBox(width: 8),
                  _InfoChip(
                    icon: Icons.schedule,
                    label: _fmtDuration(_totalDuration),
                  ),
                  const SizedBox(width: 8),
                  _InfoChip(
                    icon: Icons.airplanemode_active,
                    label: '${flights.length} vol(s)',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Small info chip ──────────────────────────────────────────────────────────

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: cs.onSurfaceVariant),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
