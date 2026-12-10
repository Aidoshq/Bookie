import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'shelf_book.dart';
import 'shelf_repository.dart';

class ShelfModel extends ChangeNotifier {
  final ShelfRepository repository;
  ShelfModel(this.repository);
  List<ShelfBook> items = [];
  bool loading = false, busy = false, _closed = false;
  ApiException? error;
  int get count => items.length;
  void _notify() {
    if (!_closed) notifyListeners();
  }

  Future<void> load() async {
    if (loading || busy) return;
    loading = true;
    error = null;
    _notify();
    try {
      items = await repository.getAll();
    } on ApiException catch (e) {
      error = e;
    } finally {
      loading = false;
      _notify();
    }
  }

  Future<ShelfBook?> save(ShelfBook item) async {
    if (busy || loading) return null;
    busy = true;
    _notify();
    try {
      final saved = item.id.isEmpty
          ? await repository.create(item)
          : await repository.update(item);
      items = [...items.where((e) => e.id != saved.id), saved];
      error = null;
      return saved;
    } finally {
      busy = false;
      _notify();
    }
  }

  Future<void> remove(String id) async {
    if (busy || loading) return;
    busy = true;
    _notify();
    try {
      await repository.delete(id);
      items = items.where((e) => e.id != id).toList();
      error = null;
    } finally {
      busy = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _closed = true;
    super.dispose();
  }
}
