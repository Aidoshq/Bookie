import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../shared/book_cover.dart';
import '../shared/list_state_view.dart';
import '../shared/routes.dart';
import 'shelf_book.dart';
import 'shelf_form.dart';
import 'shelf_model.dart';

class ShelfScreen extends StatelessWidget {
  const ShelfScreen({super.key});
  Future<void> _edit(BuildContext context, ShelfBook book) async {
    final saved = await Navigator.push<ShelfBook>(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: Routes.form),
        builder: (_) => ShelfForm(initial: book),
      ),
    );
    if (!context.mounted || saved == null) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Saved')));
  }

  Future<void> _delete(BuildContext context, ShelfBook book) async {
    final model = context.read<ShelfModel>();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove this book?'),
        content: Text(book.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (!context.mounted || confirmed != true) return;
    try {
      await model.remove(book.id);
    } on ApiException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(errorText(e))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ShelfModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('My shelf ♡'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: model.loading || model.busy
                ? null
                : () => unawaited(model.load()),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          if (model.busy) const LinearProgressIndicator(),
          Expanded(
            child: ListStateView(
              loading: model.loading,
              empty: model.items.isEmpty,
              error: model.error,
              retry: () => unawaited(model.load()),
              emptyAction: () => Navigator.pop(context),
              emptyMessage: 'Your shelf is waiting for its first book.',
              emptyLabel: 'Explore books',
              child: RefreshIndicator(
                onRefresh: model.load,
                child: ListView.builder(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(12),
                  itemCount: model.items.length,
                  itemBuilder: (context, i) {
                    final b = model.items[i];
                    return Card(
                      child: ListTile(
                        leading: BookCover(b.coverUrl),
                        title: Text(b.title),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${b.status} · ${b.pagesRead}/${b.totalPages} pages',
                            ),
                            LinearProgressIndicator(value: b.progress),
                          ],
                        ),
                        onTap: model.busy ? null : () => _edit(context, b),
                        trailing: IconButton(
                          tooltip: 'Delete',
                          onPressed: model.busy
                              ? null
                              : () => _delete(context, b),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
