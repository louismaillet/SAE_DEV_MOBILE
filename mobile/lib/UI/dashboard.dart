import 'package:flutter/material.dart';
import 'package:my_api_client/my_api_client.dart';
import 'package:dio/dio.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../viewmodel/bookmark_view_model.dart';
import 'widgets/airport_search_field.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final _api = MyApiClient(
    dio: Dio(BaseOptions(baseUrl: 'http://localhost:5000')),
  );

  List<Itinerary> _itineraries = [];

  bool _isSearching = false;
  String? _errorMessage;

  Airport? _selectedDeparture;
  Airport? _selectedArrival;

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
      );

      setState(() {
        _itineraries = response.data?.toList() ?? [];
      });
    } catch (e) {
      debugPrint(e.toString());
      setState(() {
        _errorMessage = "Erreur lors de la recherche de vols";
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

    return Scaffold(
      appBar: AppBar(title: const Text("Recherche de Vols")),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Text(
                    "Départ",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  AirportSearchField(
                    api: _api.getAirportsApi(),
                    hintText: "Aéroport de départ",
                    onSelected: (airport) =>
                        setState(() => _selectedDeparture = airport),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Arrivée",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  AirportSearchField(
                    api: _api.getAirportsApi(),
                    hintText: "Aéroport d'arrivée",
                    onSelected: (airport) =>
                        setState(() => _selectedArrival = airport),
                  ),
                  const SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: _isSearching ? null : _searchFlights,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(200, 50),
                    ),
                    child: _isSearching
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text("Rechercher"),
                  ),
                  if (_errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                ],
              ),
            ),
            const Divider(),

            // Result List
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _itineraries.length,
              itemBuilder: (context, index) {
                final itinerary = _itineraries[index];
                final flights = itinerary.flights?.toList() ?? [];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ListTile(
                    onTap: () {
                      context.push('/itinerary-detail', extra: itinerary);
                    },
                    leading: const Icon(
                      Icons.flight_takeoff,
                      color: Colors.blue,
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
                          onPressed: () {
                            bookmarkViewModel.toggleBookmark(itinerary);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            if (!_isSearching &&
                _itineraries.isEmpty &&
                _selectedDeparture != null &&
                _selectedArrival != null)
              const Padding(
                padding: EdgeInsets.all(40.0),
                child: Column(
                  children: [
                    Icon(Icons.search_off, size: 48, color: Colors.grey),
                    SizedBox(height: 10),
                    Text(
                      "Aucun vol trouvé pour cet itinéraire",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
