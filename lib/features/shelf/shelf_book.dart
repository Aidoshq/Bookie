class ShelfBook {
  final String id, title, author, coverUrl, status, review;
  final int pagesRead, totalPages, rating;
  final DateTime dateAdded;
  const ShelfBook({
    required this.id,
    required this.title,
    required this.author,
    required this.coverUrl,
    required this.status,
    required this.pagesRead,
    required this.totalPages,
    required this.review,
    required this.rating,
    required this.dateAdded,
  });
  factory ShelfBook.fromJson(Map<String, dynamic> json) => ShelfBook(
    id: json['id'] as String,
    title: json['title'] as String,
    author: json['author'] as String,
    coverUrl: json['coverUrl'] as String? ?? '',
    status: json['status'] as String,
    pagesRead: (json['pagesRead'] as num).toInt(),
    totalPages: (json['totalPages'] as num).toInt(),
    review: json['review'] as String? ?? '',
    rating: (json['rating'] as num).toInt(),
    dateAdded: DateTime.parse(json['dateAdded'] as String),
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'author': author,
    'coverUrl': coverUrl,
    'status': status,
    'pagesRead': pagesRead,
    'totalPages': totalPages,
    'review': review,
    'rating': rating,
    'dateAdded': dateAdded.toIso8601String(),
  };
  ShelfBook copyWith({
    String? id,
    String? title,
    String? author,
    String? coverUrl,
    String? status,
    int? pagesRead,
    int? totalPages,
    String? review,
    int? rating,
    DateTime? dateAdded,
  }) => ShelfBook(
    id: id ?? this.id,
    title: title ?? this.title,
    author: author ?? this.author,
    coverUrl: coverUrl ?? this.coverUrl,
    status: status ?? this.status,
    pagesRead: pagesRead ?? this.pagesRead,
    totalPages: totalPages ?? this.totalPages,
    review: review ?? this.review,
    rating: rating ?? this.rating,
    dateAdded: dateAdded ?? this.dateAdded,
  );
  double get progress =>
      totalPages <= 0 ? 0 : (pagesRead / totalPages).clamp(0.0, 1.0).toDouble();
}
