class Book {
  final String key; // contoh: /works/OL27448W
  final String title;
  final List<String> authors;
  final int? firstPublishYear;
  final int? coverId;
  final int editionCount;

  const Book({
    required this.key,
    required this.title,
    required this.authors,
    required this.firstPublishYear,
    required this.coverId,
    required this.editionCount,
  });

  factory Book.fromJson(Map<String, dynamic> j) {
    return Book(
      key: j['key'] as String,
      title: (j['title'] as String?) ?? 'Tanpa judul',
      authors: ((j['author_name'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      firstPublishYear: (j['first_publish_year'] as num?)?.toInt(),
      coverId: (j['cover_i'] as num?)?.toInt(),
      editionCount: (j['edition_count'] as num?)?.toInt() ?? 0,
    );
  }

  String get authorText =>
      authors.isEmpty ? 'Penulis tidak diketahui' : authors.join(', ');

  /// size: 'S', 'M', atau 'L'. Null jika buku tidak punya sampul.
  String? coverUrl(String size) => coverId == null
      ? null
      : 'https://covers.openlibrary.org/b/id/$coverId-$size.jpg';
}