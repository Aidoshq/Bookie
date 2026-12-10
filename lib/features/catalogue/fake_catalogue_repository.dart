import '../../core/api/api_exception.dart';
import 'catalogue_book.dart';
import 'catalogue_repository.dart';
import 'edition.dart';

class FakeCatalogueRepository implements CatalogueRepository {
  bool shouldFail;
  FakeCatalogueRepository({this.shouldFail = false});
  @override
  Future<({List<CatalogueBook> items, bool fromCache})> search(
    String query,
  ) async {
    if (shouldFail) throw const NoConnectionException();
    const books = [
      CatalogueBook(
        key: '/works/OL66554W',
        title: 'Pride and Prejudice',
        author: 'Jane Austen',
        year: 1813,
        pages: 279,
        edition: Edition(key: '/books/example', title: 'Pride and Prejudice'),
      ),
      CatalogueBook(
        key: '/works/OL29982W',
        title: 'Little Women',
        author: 'Louisa May Alcott',
        year: 1868,
        pages: 449,
      ),
    ];
    final q = query.toLowerCase();
    return (
      items: books
          .where(
            (b) =>
                '${b.title} ${b.author}'.toLowerCase().contains(q) ||
                q == 'fiction',
          )
          .toList(),
      fromCache: false,
    );
  }
}
