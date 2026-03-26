import 'package:flutter/material.dart';
import 'package:my_api_client/my_api_client.dart';

import '../model/recent_search.dart';
import '../repository/recent_search_repository.dart';

class RecentSearchViewModel extends ChangeNotifier {
  RecentSearchViewModel({RecentSearchRepository? repository})
    : _repository = repository ?? RecentSearchRepository() {
    loadSearches();
  }

  final RecentSearchRepository _repository;

  List<RecentSearch> _searches = [];
  bool _isLoaded = false;

  List<RecentSearch> get searches => List.unmodifiable(_searches);
  bool get isLoaded => _isLoaded;

  Future<void> loadSearches() async {
    _searches = await _repository.getSearches();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> addSearch({
    required Airport departure,
    required Airport arrival,
    String? departureDate,
  }) async {
    final search = RecentSearch.fromAirports(
      departure: departure,
      arrival: arrival,
      departureDate: departureDate,
    );

    // Remove duplicate if exists (same route)
    _searches.removeWhere((s) => s.id == search.id);

    // Insert at the beginning
    _searches = [search, ..._searches];

    // Keep only the most recent 10
    if (_searches.length > 10) {
      _searches = _searches.sublist(0, 10);
    }

    await _repository.saveSearches(_searches);
    notifyListeners();
  }

  Future<void> clearAll() async {
    _searches = [];
    await _repository.saveSearches(_searches);
    notifyListeners();
  }
}
