import 'dart:io';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/storage/catalogue_cache.dart';
import 'catalogue_book.dart';
import 'catalogue_repository.dart';

class HttpCatalogueRepository implements CatalogueRepository {
  final ApiClient api;
  final CatalogueCache cache;
  HttpCatalogueRepository(this.api, this.cache);
  List<CatalogueBook> _parse(Object? data) {
    try {
      return (data as List)
          .map((e) => CatalogueBook.fromJson(e as Map<String, dynamic>))
          .toList();
    } on TypeError catch (e) {
      throw BadResponseException('Catalogue field: $e');
    } on FormatException catch (e) {
      throw BadResponseException('Catalogue field: ${e.message}');
    }
  }

  @override
  Future<({List<CatalogueBook> items, bool fromCache})> search(
    String query,
  ) async {
    try {
      final response = await api.get(
        '/search.json',
        query: {
          'q': query,
          'limit': '15',
          'fields': 'key,title,author_name,cover_i,first_publish_year,number_of_pages_median,editions,editions.key,editions.title',
        },
      );
      if (response is! Map<String, dynamic>) {
        throw const BadResponseException('Catalogue root');
      }
      final items = _parse(response['docs']);
      try {
        await cache.write(query, items.map((e) => e.toJson()).toList());
      } on FileSystemException {
        /* Data remains usable. */
      }
      return (items: items, fromCache: false);
    } on NoConnectionException {
      final saved = await cache.read(query);
      if (saved == null) rethrow;
      return (items: _parse(saved), fromCache: true);
    }
  }
}
