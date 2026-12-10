import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../shared/book_cover.dart';
import '../shared/routes.dart';
import '../shelf/shelf_book.dart';
import '../shelf/shelf_form.dart';
import 'catalogue_book.dart';

class CatalogueDetailScreen extends StatelessWidget {
  final CatalogueBook book;
  const CatalogueDetailScreen({super.key, required this.book});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Book details')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Center(child: BookCover(book.coverUrl, width: 150, height: 210)),
        const SizedBox(height: 16),
        Text(
          book.title,
          style: Theme.of(context).textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        Text(book.author, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        if (book.year != null) Text('First published: ${book.year}'),
        if (book.pages != null) Text('Pages (median): ${book.pages}'),
        if (book.edition != null)
          Text('Edition: ${book.edition?.title} (${book.edition?.key})'),
        OutlinedButton(
          onPressed: () async {
            final opened = await launchUrl(
              book.link,
              mode: LaunchMode.externalApplication,
            );
            if (!context.mounted || opened) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Could not open link')),
            );
          },
          child: const Text('Open in Open Library'),
        ),
        FilledButton.icon(
          icon: const Icon(Icons.favorite_border),
          label: const Text('Add to my shelf'),
          onPressed: () async {
            final saved = await Navigator.push<ShelfBook>(
              context,
              MaterialPageRoute(
                settings: const RouteSettings(name: Routes.form),
                builder: (_) => ShelfForm(
                  initial: ShelfBook(
                    id: '',
                    title: book.title,
                    author: book.author.isEmpty
                        ? 'Unknown author'
                        : book.author,
                    coverUrl: book.coverUrl,
                    status: 'Want to read',
                    pagesRead: 0,
                    totalPages: book.pages ?? 1,
                    review: '',
                    rating: 0,
                    dateAdded: DateTime.now(),
                  ),
                ),
              ),
            );
            if (!context.mounted || saved == null) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Added to your shelf ♡')),
            );
          },
        ),
      ],
    ),
  );
}
