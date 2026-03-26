import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import 'package:my_api_client/my_api_client.dart';
import 'package:provider/provider.dart';

import '../model/bookmarked_itinerary.dart';
import '../model/recent_search.dart';
import '../viewmodel/bookmark_view_model.dart';
import '../viewmodel/recent_search_view_model.dart';
import 'widgets/airport_search_field.dart';

// ---------------------------------------------------------------------------
// Data
// ---------------------------------------------------------------------------

class _PopularDestination {
  final String city;
  final String country;
  final IconData icon;

  const _PopularDestination({
    required this.city,
    required this.country,
    required this.icon,
  });
}

const _popularDestinations = [
  _PopularDestination(city: 'Paris', country: 'France', icon: Icons.apartment),
  _PopularDestination(
    city: 'New York',
    country: 'United States',
    icon: Icons.location_city,
  ),
  _PopularDestination(
    city: 'Tokyo',
    country: 'Japan',
    icon: Icons.temple_buddhist,
  ),
  _PopularDestination(
    city: 'London',
    country: 'United Kingdom',
    icon: Icons.account_balance,
  ),
  _PopularDestination(
    city: 'Dubai',
    country: 'United Arab Emirates',
    icon: Icons.business,
  ),
  _PopularDestination(city: 'Rome', country: 'Italy', icon: Icons.museum),
];

// ---------------------------------------------------------------------------
// Page
// ---------------------------------------------------------------------------

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _api = MyApiClient(
    dio: Dio(BaseOptions(baseUrl: 'http://localhost:5000')),
  );

  Airport? _selectedDeparture;
  Airport? _selectedArrival;
  DateTime? _selectedDate;

  String _formatDateForDisplay(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? today,
      firstDate: today,
      lastDate: DateTime(today.year + 2),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _onSearch() {
    context.go(
      '/search',
      extra: <String, dynamic>{
        if (_selectedDeparture != null) 'departure': _selectedDeparture,
        if (_selectedArrival != null) 'arrival': _selectedArrival,
        if (_selectedDate != null) 'date': _selectedDate,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final recentSearchVM = context.watch<RecentSearchViewModel>();
    final bookmarkVM = context.watch<BookmarkViewModel>();
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final fieldDecoration = InputDecoration(
      border: InputBorder.none,
      enabledBorder: InputBorder.none,
      focusedBorder: InputBorder.none,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Hero + search form ────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            child: Text('Où allez-vous ?', style: textTheme.headlineMedium),
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Trouvez des vols vers votre prochaine destination',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Search form card
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Card.outlined(
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Column(
                  children: [
                    // Departure
                    SizedBox(
                      height: 54,
                      child: AirportSearchField(
                        key: ValueKey(
                          'home-dep-${_selectedDeparture?.id ?? 'e'}',
                        ),
                        api: _api.getAirportsApi(),
                        hintText: 'Aéroport de départ',
                        selectedAirport: _selectedDeparture,
                        decoration: fieldDecoration.copyWith(
                          prefixIcon: const Icon(Icons.flight_takeoff_rounded),
                        ),
                        onSelected: (a) =>
                            setState(() => _selectedDeparture = a),
                      ),
                    ),
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: 16,
                      endIndent: 16,
                      color: colorScheme.outlineVariant,
                    ),
                    // Destination
                    SizedBox(
                      height: 54,
                      child: AirportSearchField(
                        key: ValueKey(
                          'home-arr-${_selectedArrival?.id ?? 'e'}',
                        ),
                        api: _api.getAirportsApi(),
                        hintText: 'Destination',
                        selectedAirport: _selectedArrival,
                        decoration: fieldDecoration.copyWith(
                          prefixIcon: const Icon(Icons.flight_land_rounded),
                        ),
                        onSelected: (a) => setState(() => _selectedArrival = a),
                      ),
                    ),
                    Divider(
                      height: 1,
                      thickness: 1,
                      indent: 16,
                      endIndent: 16,
                      color: colorScheme.outlineVariant,
                    ),
                    // Date
                    InkWell(
                      onTap: _pickDate,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _selectedDate == null
                                    ? 'Date de départ'
                                    : _formatDateForDisplay(_selectedDate!),
                                style: _selectedDate == null
                                    ? textTheme.bodyLarge?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      )
                                    : textTheme.bodyLarge,
                              ),
                            ),
                            if (_selectedDate != null)
                              GestureDetector(
                                onTap: () =>
                                    setState(() => _selectedDate = null),
                                child: const Icon(
                                  Icons.close_rounded,
                                  size: 20,
                                ),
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
                    // Search button
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                      child: SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _onSearch,
                          icon: const Icon(Icons.search),
                          label: const Text('Rechercher'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ── Recent searches ──────────────────────────────────────────
          if (recentSearchVM.isLoaded &&
              recentSearchVM.searches.isNotEmpty) ...[
            _SectionHeader(
              title: 'Recherches récentes',
              trailing: TextButton(
                onPressed: () => recentSearchVM.clearAll(),
                child: const Text('Effacer'),
              ),
            ),
            SizedBox(
              height: 108,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: recentSearchVM.searches.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) =>
                    _RecentSearchCard(search: recentSearchVM.searches[index]),
              ),
            ),
          ],

          // ── Bookmarked itineraries ───────────────────────────────────
          if (bookmarkVM.isLoaded && bookmarkVM.bookmarks.isNotEmpty) ...[
            _SectionHeader(
              title: 'Itinéraires sauvegardés',
              trailing: TextButton(
                onPressed: () => context.go('/bookmarks'),
                child: const Text('Voir tout'),
              ),
            ),
            SizedBox(
              height: 116,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: bookmarkVM.bookmarks.length.clamp(0, 5),
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) =>
                    _BookmarkCard(bookmark: bookmarkVM.bookmarks[index]),
              ),
            ),
          ],

          // ── Popular destinations ─────────────────────────────────────
          const _SectionHeader(title: 'Destinations populaires'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.45,
              ),
              itemCount: _popularDestinations.length,
              itemBuilder: (context, index) => _PopularDestinationCard(
                destination: _popularDestinations[index],
                index: index,
              ),
            ),
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section header
// ---------------------------------------------------------------------------

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing});
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 28, 12, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Recent search card — Card.outlined
// ---------------------------------------------------------------------------

class _RecentSearchCard extends StatelessWidget {
  const _RecentSearchCard({required this.search});
  final RecentSearch search;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      width: 190,
      child: Card.outlined(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            context.go(
              '/search',
              extra: <String, dynamic>{
                'departure': search.departureAirport,
                'arrival': search.arrivalAirport,
                if (search.departureDate != null)
                  'date': DateTime.tryParse(search.departureDate!),
              },
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.flight_takeoff_rounded,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        search.departureAirport.city,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelLarge,
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 7),
                  child: Icon(
                    Icons.more_vert,
                    size: 14,
                    color: colorScheme.outline,
                  ),
                ),
                Row(
                  children: [
                    Icon(
                      Icons.flight_land_rounded,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        search.arrivalAirport.city,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelLarge,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                if (search.departureDate != null)
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 12,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatDate(search.departureDate!),
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(String isoDate) {
    final parts = isoDate.split('-');
    if (parts.length == 3) return '${parts[2]}/${parts[1]}/${parts[0]}';
    return isoDate;
  }
}

// ---------------------------------------------------------------------------
// Bookmark card — Card.filled
// ---------------------------------------------------------------------------

class _BookmarkCard extends StatelessWidget {
  const _BookmarkCard({required this.bookmark});
  final BookmarkedItinerary bookmark;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final flights = bookmark.flights;
    final depCity = flights.isNotEmpty
        ? (flights.first.departureAirport?.city ??
              flights.first.departureAirportId.toString())
        : '?';
    final arrCity = flights.isNotEmpty
        ? (flights.last.arrivalAirport?.city ??
              flights.last.arrivalAirportId.toString())
        : '?';

    return SizedBox(
      width: 200,
      child: Card.filled(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () =>
              context.push('/itinerary-detail', extra: bookmark.itinerary),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.bookmark_outlined,
                      size: 16,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${bookmark.stopCount} escale(s)',
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '$depCity → $arrCity',
                  style: textTheme.titleSmall,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${flights.length} vol(s)',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 12,
                      color: colorScheme.outline,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _timeAgo(bookmark.savedAt),
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.outline,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _timeAgo(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Il y a ${diff.inHours}h';
    return 'Il y a ${diff.inDays}j';
  }
}

// ---------------------------------------------------------------------------
// Popular destination card
// ---------------------------------------------------------------------------

class _PopularDestinationCard extends StatelessWidget {
  const _PopularDestinationCard({
    required this.destination,
    required this.index,
  });
  final _PopularDestination destination;
  final int index;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final (bgColor, fgColor) = switch (index % 3) {
      0 => (colorScheme.primaryContainer, colorScheme.onPrimaryContainer),
      1 => (colorScheme.secondaryContainer, colorScheme.onSecondaryContainer),
      _ => (colorScheme.tertiaryContainer, colorScheme.onTertiaryContainer),
    };

    return Card(
      color: bgColor,
      elevation: 0,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          context.go(
            '/search',
            extra: <String, dynamic>{'arrivalCity': destination.city},
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(destination.icon, color: fgColor, size: 26),
              const Spacer(),
              Text(
                destination.city,
                style: textTheme.titleMedium?.copyWith(color: fgColor),
              ),
              const SizedBox(height: 2),
              Text(
                destination.country,
                style: textTheme.bodySmall?.copyWith(color: fgColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
