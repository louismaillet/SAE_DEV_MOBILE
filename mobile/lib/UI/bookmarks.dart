import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../viewmodel/bookmark_view_model.dart';
import 'widgets/itinerary_card.dart';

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
        return ItineraryCard(
          itinerary: bookmark.itinerary,
          isBookmarked: true,
          onBookmarkToggle: () => bookmarkViewModel.removeBookmark(bookmark.id),
          onTap: () =>
              context.push('/itinerary-detail', extra: bookmark.itinerary),
        );
      },
    );
  }
}
