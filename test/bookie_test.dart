import 'package:flutter_test/flutter_test.dart';
import 'package:bookie/core/api/api_exception.dart';
import 'package:bookie/features/catalogue/catalogue_book.dart';
import 'package:bookie/features/catalogue/catalogue_model.dart';
import 'package:bookie/features/catalogue/fake_catalogue_repository.dart';
import 'package:bookie/features/shelf/fake_shelf_repository.dart';
import 'package:bookie/features/shelf/shelf_book.dart';
import 'package:bookie/features/shelf/shelf_model.dart';

void main() {
  final draft = ShelfBook(
    id: '',
    title: 'Book',
    author: 'Author',
    coverUrl: '',
    status: 'Reading',
    pagesRead: 50,
    totalPages: 100,
    review: '',
    rating: 4,
    dateAdded: DateTime(2026, 1, 1),
  );
  test(
    'shelf JSON round trip',
    () => expect(ShelfBook.fromJson(draft.toJson()).toJson(), draft.toJson()),
  );
  test(
    'shelf wrong field type',
    () => expect(
      () => ShelfBook.fromJson(draft.toJson()..['rating'] = 'bad'),
      throwsA(isA<TypeError>()),
    ),
  );
  test('reading progress', () => expect(draft.progress, 0.5));
  test('catalogue parses nested edition and num', () {
    final b = CatalogueBook.fromJson({
      'key': '/works/1',
      'title': 'Book',
      'first_publish_year': 2000.0,
      'editions': {
        'docs': [
          {'key': '/books/1', 'title': 'Edition'},
        ],
      },
    });
    expect(b.edition?.title, 'Edition');
    expect(b.year, 2000);
    expect(CatalogueBook.fromJson(b.toJson()).edition?.key, '/books/1');
  });
  test(
    'catalogue wrong type',
    () => expect(
      () => CatalogueBook.fromJson({'key': 1, 'title': 'Book'}),
      throwsA(isA<TypeError>()),
    ),
  );
  test('fake search returns data', () async {
    final m = CatalogueModel(FakeCatalogueRepository());
    await m.load('fiction');
    expect(m.items, hasLength(2));
    m.dispose();
  });
  test('fake search returns empty', () async {
    final m = CatalogueModel(FakeCatalogueRepository());
    await m.load('no matching book');
    expect(m.items, isEmpty);
    m.dispose();
  });
  test('catalogue no connection state', () async {
    final m = CatalogueModel(FakeCatalogueRepository(shouldFail: true));
    await m.load();
    expect(m.error, isA<NoConnectionException>());
    m.dispose();
  });
  test('shelf CRUD', () async {
    final repo = FakeShelfRepository();
    final saved = await repo.create(draft);
    expect((await repo.getById(saved.id)).title, 'Book');
    final edited = await repo.update(saved.copyWith(pagesRead: 100));
    expect(edited.progress, 1);
    await repo.delete(saved.id);
    expect(await repo.getAll(), isEmpty);
  });
  test('shelf model receives server item', () async {
    final m = ShelfModel(FakeShelfRepository());
    await m.load();
    final saved = await m.save(draft);
    expect(saved?.id, '1');
    expect(m.count, 1);
    m.dispose();
  });
  test('shelf model no connection', () async {
    final m = ShelfModel(FakeShelfRepository(shouldFail: true));
    await m.load();
    expect(m.error, isA<NoConnectionException>());
    m.dispose();
  });
}
