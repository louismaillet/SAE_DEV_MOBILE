import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../model/bookmarked_itinerary.dart';

class BookmarkRepository {
  static const bookmarksKey = 'bookmarkedFlights';

  Future<List<BookmarkedItinerary>> getBookmarks() async {
    final sharedPreferences = await SharedPreferences.getInstance();
    final rawBookmarks = sharedPreferences.getString(bookmarksKey);

    if (rawBookmarks == null || rawBookmarks.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(rawBookmarks) as List<dynamic>;
      return decoded
          .map(
            (item) =>
                BookmarkedItinerary.fromJson(item as Map<String, dynamic>),
          )
          .toList();
    } catch (_) {
      await sharedPreferences.remove(bookmarksKey);
      return [];
    }
  }

  Future<void> saveBookmarks(List<BookmarkedItinerary> bookmarks) async {
    final sharedPreferences = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      bookmarks.map((bookmark) => bookmark.toJson()).toList(),
    );

    await sharedPreferences.setString(bookmarksKey, encoded);
  }
}
