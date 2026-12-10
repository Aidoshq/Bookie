import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'shelf_book.dart';
import 'shelf_repository.dart';

class HttpShelfRepository implements ShelfRepository {
  final ApiClient api;
  static const path = '/api/v1/books';
  HttpShelfRepository(this.api);
  ShelfBook _parse(Object? value) {
    try {
      return ShelfBook.fromJson(value as Map<String, dynamic>);
    } on TypeError catch (e) {
      throw BadResponseException('Shelf field: $e');
    } on FormatException catch (e) {
      throw BadResponseException('Shelf dateAdded: ${e.message}');
    }
  }

  @override
  Future<List<ShelfBook>> getAll() async {
    final data = await api.get(path);
    if (data is! List) throw const BadResponseException('Shelf list');
    return data.map(_parse).toList();
  }

  @override
  Future<ShelfBook> getById(String id) async =>
      _parse(await api.get('$path/$id'));
  @override
  Future<ShelfBook> create(ShelfBook item) async =>
      _parse(await api.post(path, item.toJson()..remove('id')));
  @override
  Future<ShelfBook> update(ShelfBook item) async =>
      _parse(await api.put('$path/${item.id}', item.toJson()..remove('id')));
  @override
  Future<void> delete(String id) async {
    await api.delete('$path/$id');
  }
}
