import 'package:flutter/material.dart';
import 'package:my_api_client/my_api_client.dart';

import 'airport_search_field.dart';

class FlightSearchPanel extends StatelessWidget {
  const FlightSearchPanel({
    super.key,
    required this.api,
    required this.departureAirport,
    required this.arrivalAirport,
    required this.departureDate,
    required this.onDepartureSelected,
    required this.onArrivalSelected,
    required this.onPickDate,
    this.onSearch,
    this.onClearDate,
    this.onSwapAirports,
    this.maxStops,
    this.onMaxStopsChanged,
    this.showMaxStops = false,
    this.isSearching = false,
    this.searchButtonLabel = 'Rechercher',
  });

  final AirportsApi api;
  final Airport? departureAirport;
  final Airport? arrivalAirport;
  final DateTime? departureDate;
  final ValueChanged<Airport> onDepartureSelected;
  final ValueChanged<Airport> onArrivalSelected;
  final VoidCallback onPickDate;
  final VoidCallback? onSearch;
  final VoidCallback? onClearDate;
  final VoidCallback? onSwapAirports;
  final int? maxStops;
  final ValueChanged<int?>? onMaxStopsChanged;
  final bool showMaxStops;
  final bool isSearching;
  final String searchButtonLabel;

  String _formatDateForDisplay(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide(color: colorScheme.outlineVariant),
    );

    final rowDecoration = InputDecoration(
      filled: true,
      fillColor: colorScheme.surfaceContainerLow,
      border: inputBorder,
      enabledBorder: inputBorder,
      focusedBorder: inputBorder.copyWith(
        borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.centerRight,
          children: [
            Column(
              children: [
                AirportSearchField(
                  key: ValueKey(
                    'panel-departure-${departureAirport?.id ?? 'empty'}',
                  ),
                  api: api,
                  hintText: 'Aéroport de départ',
                  selectedAirport: departureAirport,
                  excludeAirportId: arrivalAirport?.id,
                  decoration: rowDecoration.copyWith(
                    labelText: 'Départ',
                    prefixIcon: const Icon(Icons.flight_takeoff_rounded),
                    contentPadding: const EdgeInsets.fromLTRB(16, 18, 72, 18),
                  ),
                  onSelected: onDepartureSelected,
                ),
                const SizedBox(height: 12),
                AirportSearchField(
                  key: ValueKey(
                    'panel-arrival-${arrivalAirport?.id ?? 'empty'}',
                  ),
                  api: api,
                  hintText: 'Aéroport d\'arrivée',
                  selectedAirport: arrivalAirport,
                  excludeAirportId: departureAirport?.id,
                  decoration: rowDecoration.copyWith(
                    labelText: 'Destination',
                    prefixIcon: const Icon(Icons.flight_land_rounded),
                    contentPadding: const EdgeInsets.fromLTRB(16, 18, 72, 18),
                  ),
                  onSelected: onArrivalSelected,
                ),
              ],
            ),
            if (onSwapAirports != null)
              Positioned(
                top: 60,
                right: 12,
                child: Material(
                  color: colorScheme.secondaryContainer,
                  shape: const CircleBorder(),
                  elevation: 1,
                  child: IconButton(
                    onPressed:
                        (departureAirport == null && arrivalAirport == null)
                        ? null
                        : onSwapAirports,
                    color: colorScheme.onSecondaryContainer,
                    tooltip: 'Inverser départ et arrivée',
                    icon: const Icon(Icons.swap_vert_rounded),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Material(
          color: colorScheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: colorScheme.outlineVariant),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onPickDate,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today_rounded),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Date de départ',
                          style: textTheme.labelMedium?.copyWith(
                            color: colorScheme.primary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          departureDate == null
                              ? 'Choisir une date'
                              : _formatDateForDisplay(departureDate!),
                          style: departureDate == null
                              ? textTheme.bodyLarge?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                )
                              : textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                  if (departureDate != null && onClearDate != null)
                    IconButton(
                      onPressed: onClearDate,
                      icon: const Icon(Icons.close_rounded),
                      tooltip: 'Effacer la date',
                    )
                  else
                    Icon(
                      Icons.chevron_right_rounded,
                      color: colorScheme.onSurfaceVariant,
                    ),
                ],
              ),
            ),
          ),
        ),
        if (showMaxStops) ...[
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Escales maximum',
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<int?>(
              segments: const [
                ButtonSegment(value: null, label: Text('Tous')),
                ButtonSegment(value: 0, label: Text('Direct')),
                ButtonSegment(value: 1, label: Text('1 max')),
                ButtonSegment(value: 2, label: Text('2 max')),
              ],
              selected: {maxStops},
              onSelectionChanged: onMaxStopsChanged == null
                  ? null
                  : (selection) => onMaxStopsChanged!(selection.first),
            ),
          ),
        ],
        if (onSearch != null) ...[
          SizedBox(height: showMaxStops ? 16 : 12),
          FilledButton.icon(
            onPressed: isSearching ? null : onSearch,
            icon: isSearching
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.search),
            label: Text(searchButtonLabel),
          ),
        ],
      ],
    );
  }
}
