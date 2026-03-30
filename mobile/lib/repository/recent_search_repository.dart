import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/recent_search.dart';

class RecentSearchRepository {
  static const _key = 'recentSearches';
  static const _maxItems = 10;

  Future<List<RecentSearch>> getSearches() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);

    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => RecentSearch.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      await prefs.remove(_key);
      return [];
    }
  }

  Future<void> saveSearches(List<RecentSearch> searches) async {
    final prefs = await SharedPreferences.getInstance();
    final trimmed = searches.take(_maxItems).toList();
    final encoded = jsonEncode(trimmed.map((s) => s.toJson()).toList());
    await prefs.setString(_key, encoded);
  }
}
