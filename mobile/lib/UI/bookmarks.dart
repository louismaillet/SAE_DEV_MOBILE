import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../model/bookmarked_itinerary.dart';
import '../viewmodel/bookmark_view_model.dart';

class BookmarksPage extends StatelessWidget {
  const BookmarksPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bookmarkViewModel = context.watch<BookmarkViewModel>();
    final colorScheme = Theme.of(context).colorScheme;

    if (!bookmarkViewModel.isLoaded) {
      return const Center(child: CircularProgressIndicator());
    }

    if (bookmarkViewModel.bookmarks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.bookmark_border,
                size: 48,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 12),
              Text(
                'Aucun vol enregistré',
                style: TextStyle(color: colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: bookmarkViewModel.bookmarks.length,
      itemBuilder: (context, index) {
        final bookmark = bookmarkViewModel.bookmarks[index];
        return _BookmarkCard(bookmark: bookmark);
      },
    );
  }
}

class _BookmarkCard extends StatelessWidget {
  const _BookmarkCard({required this.bookmark});

  final BookmarkedItinerary bookmark;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        onTap: () {
          context.push('/itinerary-detail', extra: bookmark.itinerary);
        },
        leading: Icon(Icons.flight_takeoff, color: colorScheme.primary),
        title: Text('Itinéraire sauvegardé'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: bookmark.flights
              .map(
                (flight) => Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Vol ${flight.number}: ${flight.departureAirport?.name ?? flight.departureAirportId} → ${flight.arrivalAirport?.name ?? flight.arrivalAirportId}',
                  ),
                ),
              )
              .toList(),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${bookmark.stopCount} escale(s)'),
            IconButton(
              icon: const Icon(Icons.bookmark_remove),
              tooltip: 'Retirer des favoris',
              onPressed: () {
                context.read<BookmarkViewModel>().removeBookmark(bookmark.id);
              },
            ),
          ],
        ),
      ),
    );
  }
}
