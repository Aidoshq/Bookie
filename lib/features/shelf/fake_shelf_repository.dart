import '../../core/api/api_exception.dart';
import 'shelf_book.dart';
import 'shelf_repository.dart';

class FakeShelfRepository implements ShelfRepository {
  bool shouldFail;
  int _next = 1;
  final List<ShelfBook> _items = [];
  FakeShelfRepository({this.shouldFail = false});
  void _check() {
    if (shouldFail) throw const NoConnectionException();
  }

  @override
  Future<List<ShelfBook>> getAll() async {
    _check();
    return List.of(_items);
  }

  @override
  Future<ShelfBook> getById(String id) async {
    _check();
    for (final item in _items) {
      if (item.id == id) return item;
    }
    throw const NotFoundException();
  }

  @override
  Future<ShelfBook> create(ShelfBook item) async {
    _check();
    final saved = item.copyWith(id: '${_next++}');
    _items.add(saved);
    return saved;
  }

  @override
  Future<ShelfBook> update(ShelfBook item) async {
    await getById(item.id);
    _items[_items.indexWhere((e) => e.id == item.id)] = item;
    return item;
  }

  @override
  Future<void> delete(String id) async {
    await getById(id);
    _items.removeWhere((e) => e.id == id);
  }
}
