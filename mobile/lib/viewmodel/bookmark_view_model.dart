import 'package:flutter/material.dart';
import 'package:my_api_client/my_api_client.dart';
import '../model/bookmarked_itinerary.dart';
import '../repository/bookmark_repository.dart';
import '../service/notification_service.dart';

class BookmarkViewModel extends ChangeNotifier {
  BookmarkViewModel({BookmarkRepository? repository})
    : _repository = repository ?? BookmarkRepository() {
    loadBookmarks();
  }

  final BookmarkRepository _repository;
  List<BookmarkedItinerary> _bookmarks = [];
  bool _isLoaded = false;

  List<BookmarkedItinerary> get bookmarks => List.unmodifiable(_bookmarks);
  bool get isLoaded => _isLoaded;

  Future<void> loadBookmarks() async {
    _bookmarks = await _repository.getBookmarks();
    _isLoaded = true;
    notifyListeners();
  }

  bool isBookmarked(Itinerary itinerary) {
    final flights = itinerary.flights?.toList() ?? <Flight>[];
    if (flights.isEmpty) return false;
    final id = BookmarkedItinerary.buildIdFromFlights(flights);
    return _bookmarks.any((bookmark) => bookmark.id == id);
  }

  Future<void> toggleBookmark(Itinerary itinerary) async {
    final flights = itinerary.flights?.toList() ?? <Flight>[];
    if (flights.isEmpty) return;

    final id = BookmarkedItinerary.buildIdFromFlights(flights);
    final existingIndex = _bookmarks.indexWhere(
      (bookmark) => bookmark.id == id,
    );

    if (existingIndex >= 0) {
      _bookmarks.removeAt(existingIndex);
    } else {
      _bookmarks = [
        BookmarkedItinerary.fromItinerary(itinerary),
        ..._bookmarks,
      ];
    }

    await _repository.saveBookmarks(_bookmarks);
    await NotificationService().checkAndScheduleNotifications();
    notifyListeners();
  }

  Future<void> removeBookmark(String id) async {
    _bookmarks.removeWhere((bookmark) => bookmark.id == id);
    await _repository.saveBookmarks(_bookmarks);
    await NotificationService().checkAndScheduleNotifications();
    notifyListeners();
  }
}
