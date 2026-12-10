import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'catalogue_book.dart';
import 'catalogue_repository.dart';

class CatalogueModel extends ChangeNotifier {
  final CatalogueRepository repository;
  CatalogueModel(this.repository, {this.query = 'fiction'});
  String query;
  bool loading = false, fromCache = false;
  ApiException? error;
  List<CatalogueBook> items = [];
  int _generation = 0;
  bool _closed = false;
  Future<void> load([String? value]) async {
    final generation = ++_generation;
    query = value == null || value.trim().isEmpty
        ? (value == null ? query : 'fiction')
        : value.trim();
    loading = true;
    error = null;
    fromCache = false;
    notifyListeners();
    try {
      final result = await repository.search(query);
      if (_closed || generation != _generation) return;
      items = result.items;
      fromCache = result.fromCache;
    } on ApiException catch (e) {
      if (_closed || generation != _generation) return;
      error = e;
    } finally {
      if (!_closed && generation == _generation) {
        loading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _closed = true;
    _generation++;
    super.dispose();
  }
}
