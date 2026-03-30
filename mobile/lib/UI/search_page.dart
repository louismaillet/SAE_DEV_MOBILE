import 'package:flutter/material.dart';
import 'package:my_api_client/my_api_client.dart';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../viewmodel/bookmark_view_model.dart';
import '../viewmodel/recent_search_view_model.dart';
import 'widgets/flight_search_panel.dart';
import 'widgets/itinerary_card.dart';

class SearchPage extends StatefulWidget {
  final Airport? initialDeparture;
  final Airport? initialArrival;
  final DateTime? initialDate;
  final String? initialArrivalCity;
  final int? initialMaxStops;

  const SearchPage({
    super.key,
    this.initialDeparture,
    this.initialArrival,
    this.initialDate,
    this.initialArrivalCity,
    this.initialMaxStops = 0,
  });

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  static const int _perPage = 20;

  final _api = MyApiClient(
    dio: Dio(BaseOptions(baseUrl: 'http://localhost:5000')),
  );
  final ScrollController _scrollController = ScrollController();

  List<Itinerary> _itineraries = [];

  bool _isSearching = false;
  bool _isLoadingMore = false;
  bool _hasSearched = false;
  String? _errorMessage;
  int _currentPage = 1;
  int _totalPages = 1;

  Airport? _selectedDeparture;
  Airport? _selectedArrival;
  DateTime? _selectedDepartureDate;
  int? _maxStops;

  bool get _canSearch =>
      _selectedDeparture != null &&
      _selectedArrival != null &&
      _selectedDepartureDate != null;

  bool get _isDepartureDateMissing =>
      _selectedDeparture != null &&
      _selectedArrival != null &&
      _selectedDepartureDate == null;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _selectedDeparture = widget.initialDeparture;
    _selectedArrival = widget.initialArrival;
    _selectedDepartureDate = widget.initialDate;
    _maxStops = widget.initialMaxStops ?? 0;

    if (widget.initialArrivalCity != null && _selectedArrival == null) {
      _lookupArrivalCity(widget.initialArrivalCity!);
    } else if (_canSearch) {
      // Auto-search when all required criteria are provided
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _searchFlights();
      });
    }
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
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

    setState(() => _selectedDepartureDate = pickedDate);
    if (_selectedDeparture != null && _selectedArrival != null) {
      _searchFlights();
    }
  }

  void _resetSearchState() {
    setState(() {
      _itineraries = [];
      _hasSearched = false;
      _currentPage = 1;
      _totalPages = 1;
      _errorMessage = null;
    });
  }

  bool get _canLoadMorePages => _currentPage < _totalPages;

  void _onScroll() {
    if (!_scrollController.hasClients ||
        _isSearching ||
        _isLoadingMore ||
        !_canLoadMorePages ||
        !_hasSearched) {
      return;
    }

    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      _loadMoreFlights();
    }
  }

  void _refreshSearchResults() {
    if (_canSearch) {
      _searchFlights();
      return;
    }

    _resetSearchState();
  }

  void _swapAirports() {
    setState(() {
      final departure = _selectedDeparture;
      _selectedDeparture = _selectedArrival;
      _selectedArrival = departure;
    });
    _refreshSearchResults();
  }

  Future<void> _searchFlights() async {
    if (!_canSearch) return;

    setState(() {
      _isSearching = true;
      _errorMessage = null;
      _itineraries = [];
      _currentPage = 1;
      _totalPages = 1;
    });

    try {
      final response = await _api.getFlightsApi().getFlightSearchResource(
        page: _currentPage,
        perPage: _perPage,
        departureAirportId: _selectedDeparture!.id.toString(),
        arrivalAirportId: _selectedArrival!.id.toString(),
        departureDate: _selectedDepartureDate == null
            ? null
            : _formatDateForApi(_selectedDepartureDate!),
        maxStops: _maxStops?.toString(),
      );

      final paginatedResults = response.data;

      setState(() {
        _itineraries = paginatedResults?.items?.toList() ?? [];
        _hasSearched = true;
        _currentPage = paginatedResults?.pagination?.page ?? 1;
        _totalPages = paginatedResults?.pagination?.pages ?? 1;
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

  Future<void> _loadMoreFlights() async {
    if (!_canSearch || _isSearching || _isLoadingMore || !_canLoadMorePages) {
      return;
    }

    setState(() {
      _isLoadingMore = true;
      _errorMessage = null;
    });

    try {
      final nextPage = _currentPage + 1;
      final response = await _api.getFlightsApi().getFlightSearchResource(
        page: nextPage,
        perPage: _perPage,
        departureAirportId: _selectedDeparture!.id.toString(),
        arrivalAirportId: _selectedArrival!.id.toString(),
        departureDate: _selectedDepartureDate == null
            ? null
            : _formatDateForApi(_selectedDepartureDate!),
        maxStops: _maxStops?.toString(),
      );

      final paginatedResults = response.data;
      final nextItems = paginatedResults?.items?.toList() ?? [];

      if (!mounted) return;

      setState(() {
        _currentPage = nextPage;
        _itineraries = [..._itineraries, ...nextItems];
        _totalPages = paginatedResults?.pagination?.pages ?? _totalPages;
      });
    } catch (e) {
      debugPrint(e.toString());
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Erreur lors du chargement des vols suivants';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingMore = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookmarkViewModel = context.watch<BookmarkViewModel>();
    final colorScheme = Theme.of(context).colorScheme;
    return ListView(
      controller: _scrollController,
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
                onDepartureSelected: (airport) {
                  setState(() => _selectedDeparture = airport);
                  _refreshSearchResults();
                },
                onArrivalSelected: (airport) {
                  setState(() => _selectedArrival = airport);
                  _refreshSearchResults();
                },
                onPickDate: _pickDepartureDate,
                onClearDate: () {
                  setState(() => _selectedDepartureDate = null);
                  _refreshSearchResults();
                },
                onSwapAirports: _swapAirports,
                maxStops: _maxStops,
                onMaxStopsChanged: (value) {
                  setState(() => _maxStops = value);
                  _refreshSearchResults();
                },
                showMaxStops: true,
                isSearching: _isSearching,
              ),
              if (_isDepartureDateMissing)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    'Sélectionnez une date de départ pour lancer la recherche.',
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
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
        if (_isSearching || _hasSearched || _itineraries.isNotEmpty)
          const Divider(),
        if (_isSearching)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (!_isSearching)
          ..._itineraries.map(
            (itinerary) => ItineraryCard(
              itinerary: itinerary,
              isBookmarked: bookmarkViewModel.isBookmarked(itinerary),
              onBookmarkToggle: () =>
                  bookmarkViewModel.toggleBookmark(itinerary),
              onTap: () => context.push('/itinerary-detail', extra: itinerary),
            ),
          ),
        if (_isLoadingMore)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          ),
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
                  'Aucun vol trouvé pour cet itinéraire',
                  style: TextStyle(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}
