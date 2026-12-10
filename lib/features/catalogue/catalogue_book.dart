import 'edition.dart';

class CatalogueBook {
  final String key, title, author;
  final int? cover, year, pages;
  final Edition? edition;
  const CatalogueBook({
    required this.key,
    required this.title,
    required this.author,
    this.cover,
    this.year,
    this.pages,
    this.edition,
  });
  factory CatalogueBook.fromJson(Map<String, dynamic> json) {
    final authors =
        (json['author_name'] as List?)?.cast<String>() ?? const <String>[];
    final editions =
        (json['editions'] as Map<String, dynamic>?)?['docs'] as List?;
    return CatalogueBook(
      key: json['key'] as String,
      title: json['title'] as String,
      author: authors.join(', '),
      cover: (json['cover_i'] as num?)?.toInt(),
      year: (json['first_publish_year'] as num?)?.toInt(),
      pages: (json['number_of_pages_median'] as num?)?.toInt(),
      edition: editions == null || editions.isEmpty
          ? null
          : Edition.fromJson(editions.first as Map<String, dynamic>),
    );
  }
  Map<String, dynamic> toJson() => {
    'key': key,
    'title': title,
    'author_name': author.isEmpty ? <String>[] : [author],
    'cover_i': cover,
    'first_publish_year': year,
    'number_of_pages_median': pages,
    if (edition != null)
      'editions': {
        'docs': [edition?.toJson()],
      },
  };
  CatalogueBook copyWith({
    String? key,
    String? title,
    String? author,
    int? cover,
    int? year,
    int? pages,
    Edition? edition,
  }) => CatalogueBook(
    key: key ?? this.key,
    title: title ?? this.title,
    author: author ?? this.author,
    cover: cover ?? this.cover,
    year: year ?? this.year,
    pages: pages ?? this.pages,
    edition: edition ?? this.edition,
  );
  String get coverUrl =>
      cover == null ? '' : 'https://covers.openlibrary.org/b/id/$cover-M.jpg';
  Uri get link =>
      Uri.https('openlibrary.org', key.startsWith('/') ? key : '/works/$key');
}
