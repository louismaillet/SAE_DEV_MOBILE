import 'package:flutter/material.dart';
import 'package:my_api_client/my_api_client.dart';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../viewmodel/bookmark_view_model.dart';
import '../viewmodel/recent_search_view_model.dart';
import 'widgets/flight_search_panel.dart';

class Dashboard extends StatefulWidget {
  final Airport? initialDeparture;
  final Airport? initialArrival;
  final DateTime? initialDate;
  final String? initialArrivalCity;
  final int? initialMaxStops;

  const Dashboard({
    super.key,
    this.initialDeparture,
    this.initialArrival,
    this.initialDate,
    this.initialArrivalCity,
    this.initialMaxStops,
  });

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final _api = MyApiClient(
    dio: Dio(BaseOptions(baseUrl: 'http://localhost:5000')),
  );

  List<Itinerary> _itineraries = [];

  bool _isSearching = false;
  bool _hasSearched = false;
  String? _errorMessage;

  Airport? _selectedDeparture;
  Airport? _selectedArrival;
  DateTime? _selectedDepartureDate;
  int? _maxStops;

  @override
  void initState() {
    super.initState();
    _selectedDeparture = widget.initialDeparture;
    _selectedArrival = widget.initialArrival;
    _selectedDepartureDate = widget.initialDate;
    _maxStops = widget.initialMaxStops;

    if (widget.initialArrivalCity != null && _selectedArrival == null) {
      _lookupArrivalCity(widget.initialArrivalCity!);
    } else if (_selectedDeparture != null && _selectedArrival != null) {
      // Auto-search when both airports are provided
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _searchFlights();
      });
    }
  }

  Future<void> _lookupArrivalCity(String city) async {
    try {
      final response = await _api.getAirportsApi().getAirportListResource(
        search: city,
        perPage: 1,
      );
      final airports = response.data?.items?.toList() ?? [];
      if (airports.isNotEmpty && mounted) {
        setState(() => _selectedArrival = airports.first);
      }
    } catch (_) {
      // Silently fail – user can still search manually
    }
  }

  String _formatDateForApi(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Future<void> _pickDepartureDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDepartureDate ?? today,
      firstDate: today,
      lastDate: DateTime(today.year + 2),
    );

    if (pickedDate == null) return;

    setState(() {
      _selectedDepartureDate = pickedDate;
      _itineraries = [];
      _errorMessage = null;
      _hasSearched = false;
    });
  }

  void _swapAirports() {
    setState(() {
      final departure = _selectedDeparture;
      _selectedDeparture = _selectedArrival;
      _selectedArrival = departure;
      _itineraries = [];
      _errorMessage = null;
      _hasSearched = false;
    });
  }

  Future<void> _searchFlights() async {
    if (_selectedDeparture == null || _selectedArrival == null) return;

    setState(() {
      _isSearching = true;
      _errorMessage = null;
      _itineraries = [];
    });

    try {
      final response = await _api.getFlightsApi().getFlightSearchResource(
        departureAirportId: _selectedDeparture!.id.toString(),
        arrivalAirportId: _selectedArrival!.id.toString(),
        departureDate: _selectedDepartureDate == null
            ? null
            : _formatDateForApi(_selectedDepartureDate!),
        maxStops: _maxStops?.toString(),
      );

      setState(() {
        _itineraries = response.data?.toList() ?? [];
        _hasSearched = true;
      });

      // Save recent search
      if (mounted) {
        context.read<RecentSearchViewModel>().addSearch(
          departure: _selectedDeparture!,
          arrival: _selectedArrival!,
          departureDate: _selectedDepartureDate == null
              ? null
              : _formatDateForApi(_selectedDepartureDate!),
        );
      }
    } catch (e) {
      debugPrint(e.toString());
      setState(() {
        _errorMessage = "Erreur lors de la recherche de vols";
        _hasSearched = true;
      });
    } finally {
      setState(() {
        _isSearching = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookmarkViewModel = context.watch<BookmarkViewModel>();
    final colorScheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                FlightSearchPanel(
                  api: _api.getAirportsApi(),
                  departureAirport: _selectedDeparture,
                  arrivalAirport: _selectedArrival,
                  departureDate: _selectedDepartureDate,
                  onDepartureSelected: (airport) =>
                      setState(() => _selectedDeparture = airport),
                  onArrivalSelected: (airport) =>
                      setState(() => _selectedArrival = airport),
                  onPickDate: _pickDepartureDate,
                  onClearDate: () {
                    setState(() {
                      _selectedDepartureDate = null;
                      _itineraries = [];
                      _errorMessage = null;
                      _hasSearched = false;
                    });
                  },
                  onSwapAirports: _swapAirports,
                  maxStops: _maxStops,
                  onMaxStopsChanged: (value) {
                    setState(() {
                      _maxStops = value;
                      _itineraries = [];
                      _errorMessage = null;
                      _hasSearched = false;
                    });
                  },
                  showMaxStops: true,
                  isSearching: _isSearching,
                  onSearch: _searchFlights,
                ),
                if (_errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      _errorMessage!,
                      style: TextStyle(color: colorScheme.error),
                    ),
                  ),
              ],
            ),
          ),

          if (_hasSearched || _itineraries.isNotEmpty) const Divider(),

          // ── Result List ───────────────────────────────────────────────
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _itineraries.length,
            itemBuilder: (context, index) {
              final itinerary = _itineraries[index];
              final flights = itinerary.flights?.toList() ?? [];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  onTap: () {
                    context.push('/itinerary-detail', extra: itinerary);
                  },
                  leading: Icon(
                    Icons.flight_takeoff,
                    color: colorScheme.primary,
                  ),
                  title: Text("Itinéraire ${index + 1}"),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: flights
                        .map(
                          (f) => Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              "Vol ${f.number}: ${f.departureAirportId} → ${f.arrivalAirportId}",
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "${flights.isEmpty ? 0 : flights.length - 1} escale(s)",
                      ),
                      IconButton(
                        icon: Icon(
                          bookmarkViewModel.isBookmarked(itinerary)
                              ? Icons.bookmark
                              : Icons.bookmark_border,
                        ),
                        tooltip: bookmarkViewModel.isBookmarked(itinerary)
                            ? 'Retirer des favoris'
                            : 'Ajouter aux favoris',
                        onPressed: () =>
                            bookmarkViewModel.toggleBookmark(itinerary),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // ── Empty state ───────────────────────────────────────────────
          if (!_isSearching &&
              _hasSearched &&
              _itineraries.isEmpty &&
              _errorMessage == null)
            Padding(
              padding: const EdgeInsets.all(40.0),
              child: Column(
                children: [
                  Icon(
                    Icons.search_off,
                    size: 48,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Aucun vol trouvé pour cet itinéraire",
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
