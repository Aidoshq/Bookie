import 'catalogue_book.dart';

abstract interface class CatalogueRepository {
  Future<({List<CatalogueBook> items, bool fromCache})> search(String query);
}
