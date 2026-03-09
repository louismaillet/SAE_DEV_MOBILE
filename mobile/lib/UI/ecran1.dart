import 'package:flutter/material.dart';
import 'package:my_api_client/my_api_client.dart';
import 'package:dio/dio.dart';

class ScreenOne extends StatefulWidget {
  const ScreenOne({super.key});

  @override
  State<ScreenOne> createState() => _ScreenOneState();
}

class _ScreenOneState extends State<ScreenOne> {
  // 1. Initialize the API Client
  final _api = MyApiClient(dio: Dio(BaseOptions(baseUrl: 'http://localhost:5000')));    
  List<Airport> _airports = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchAirports();
  }

  // 2. Fetch data from your generated API
  Future<void> _fetchAirports() async {
    try {
      // Note: The method name might vary slightly based on your swagger tags
      final response = await _api.getAirportsApi().getAirportListResource();
      
      setState(() {
        // BuiltValue returns a BuiltList, we convert it to a standard List
        _airports = response.data?.toList() ?? [];
        _isLoading = false;
      });
    } catch (e) {
      print(e);
      setState(() {
        _errorMessage = "Erreur lors du chargement des aéroports";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_errorMessage != null) return Center(child: Text(_errorMessage!));

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text("Départ"),
          DropdownMenu<Airport>(
            width: 300,
            hintText: "Sélectionnez un aéroport",
            dropdownMenuEntries: _airports.map((Airport airport) {
              return DropdownMenuEntry<Airport>(
                value: airport,
                label: "${airport.name} (${airport.id})",
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          const Text("Arrivée"),
          DropdownMenu<Airport>(
            width: 300,
            hintText: "Sélectionnez un aéroport",
            dropdownMenuEntries: _airports.map((Airport airport) {
              return DropdownMenuEntry<Airport>(
                value: airport,
                label: "${airport.name} (${airport.id})",
              );
            }).toList(),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: () {
              // Action de recherche
            },
            child: const Text("Rechercher"),
          ),
        ],
      ),
    );
  }
}