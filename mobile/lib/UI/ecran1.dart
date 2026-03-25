import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:my_api_client/my_api_client.dart';
import 'package:dio/dio.dart';

class ScreenOne extends StatefulWidget {
  const ScreenOne({super.key});

  @override
  State<ScreenOne> createState() => _ScreenOneState();
}

class _ScreenOneState extends State<ScreenOne> {
  final _api = MyApiClient(
    dio: Dio(BaseOptions(baseUrl: 'http://localhost:5000')),
  );

  List<Airport> _airports = [];
  List<Itinerary> _itineraries = [];

  bool _isLoading = true;
  bool _isSearching = false;
  String? _errorMessage;

  Airport? _selectedDeparture;
  Airport? _selectedArrival;

  @override
  void initState() {
    super.initState();
    _fetchAirports();
  }

  Future<void> _fetchAirports() async {
    try {
      final response = await _api.getAirportsApi().getAirportListResource();
      setState(() {
        _airports = response.data?.items?.toList() ?? [];
        _isLoading = false;
      });
    } catch (e) {
      debugPrint(e.toString());
      setState(() {
        _errorMessage = "Erreur lors du chargement des aéroports";
        _isLoading = false;
      });
    }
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
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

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
                  DropdownMenu<Airport>(
                    width: MediaQuery.of(context).size.width - 32,
                    hintText: "Sélectionnez un aéroport",
                    onSelected: (Airport? value) =>
                        setState(() => _selectedDeparture = value),
                    dropdownMenuEntries: _airports.map((Airport airport) {
                      return DropdownMenuEntry<Airport>(
                        value: airport,
                        label: "${airport.name} (${airport.id})",
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Arrivée",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  DropdownMenu<Airport>(
                    width: MediaQuery.of(context).size.width - 32,
                    hintText: "Sélectionnez un aéroport",
                    onSelected: (Airport? value) =>
                        setState(() => _selectedArrival = value),
                    dropdownMenuEntries: _airports.map((Airport airport) {
                      return DropdownMenuEntry<Airport>(
                        value: airport,
                        label: "${airport.name} (${airport.id})",
                      );
                    }).toList(),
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
                    trailing: Text("${flights.length - 1} escale(s)"),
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
