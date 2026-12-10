import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../shared/book_cover.dart';
import '../shared/list_state_view.dart';
import '../shared/routes.dart';
import '../shelf/shelf_model.dart';
import '../shelf/shelf_screen.dart';
import '../settings/settings_screen.dart';
import 'catalogue_book.dart';
import 'catalogue_detail_screen.dart';
import 'catalogue_model.dart';

class CatalogueScreen extends StatefulWidget {
  const CatalogueScreen({super.key});
  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  final _search = TextEditingController();
  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CatalogueModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('bookie ♡'),
        actions: [
          IconButton(
            tooltip: 'My shelf',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                settings: const RouteSettings(name: Routes.shelf),
                builder: (_) => const ShelfScreen(),
              ),
            ),
            icon: const ShelfBadge(),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                settings: const RouteSettings(name: Routes.settings),
                builder: (_) => const SettingsScreen(),
              ),
            ),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Icon(
                      Icons.favorite_border,
                      color: Theme.of(context).colorScheme.primary,
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'your little reading world',
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text('find it. read it. love it.'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              onSubmitted: (q) => unawaited(model.load(q)),
              decoration: InputDecoration(
                labelText: 'Find your next book',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  tooltip: 'Search',
                  onPressed: model.loading
                      ? null
                      : () => unawaited(model.load(_search.text)),
                  icon: const Icon(Icons.arrow_forward),
                ),
              ),
            ),
          ),
          if (model.fromCache)
            const ListTile(
              leading: Icon(Icons.cloud_off),
              title: Text('Offline · showing saved books'),
            ),
          Expanded(
            child: ListStateView(
              loading: model.loading,
              empty: model.items.isEmpty,
              error: model.error,
              retry: () => unawaited(model.load()),
              emptyAction: () {
                _search.clear();
                unawaited(model.load('fiction'));
              },
              emptyMessage: 'No matching books.',
              emptyLabel: 'Explore fiction',
              child: _CatalogueList(items: model.items, refresh: model.load),
            ),
          ),
        ],
      ),
    );
  }
}

class ShelfBadge extends StatelessWidget {
  const ShelfBadge({super.key});
  @override
  Widget build(BuildContext context) {
    // Only the count changes this badge; unrelated state does not rebuild it.
    final count = context.select<ShelfModel, int>((m) => m.count);
    return Badge(
      label: Text('$count'),
      child: const Icon(Icons.favorite_border),
    );
  }
}

class _CatalogueList extends StatelessWidget {
  final List<CatalogueBook> items;
  final Future<void> Function() refresh;
  const _CatalogueList({required this.items, required this.refresh});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      Widget tile(int index) {
        final book = items[index];
        return Card(
          child: InkWell(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                settings: const RouteSettings(name: Routes.detail),
                builder: (_) => CatalogueDetailScreen(book: book),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  BookCover(book.coverUrl),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          book.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          book.author,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (book.year != null) Text('${book.year}'),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
            ),
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: refresh,
        child: constraints.maxWidth >= 600
            ? GridView.builder(
                padding: const EdgeInsets.all(12),
                physics: const AlwaysScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 430,
                  mainAxisExtent: 132,
                ),
                itemCount: items.length,
                itemBuilder: (_, i) => tile(i),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: items.length,
                itemBuilder: (_, i) => tile(i),
              ),
      );
    },
  );
}
