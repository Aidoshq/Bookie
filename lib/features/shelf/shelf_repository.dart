import 'shelf_book.dart';

abstract interface class ShelfRepository {
  Future<List<ShelfBook>> getAll();
  Future<ShelfBook> getById(String id);
  Future<ShelfBook> create(ShelfBook item);
  Future<ShelfBook> update(ShelfBook item);
  Future<void> delete(String id);
}
