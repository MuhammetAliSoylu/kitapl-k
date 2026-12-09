enum ReadStatus { reading, read, toRead }

extension ReadStatusX on ReadStatus {
  String get label => switch (this) {
        ReadStatus.reading => 'Okunuyor',
        ReadStatus.read => 'Okundu',
        ReadStatus.toRead => 'Sonra okunacak',
      };
}

class Book {
  int? id;
  String googleId;
  String title;
  String author;
  String coverUrl;
  String category;
  int pageCount;
  int currentPage;
  int rating; // 0 = puanlanmadı
  ReadStatus status;
  String note;
  DateTime addedAt;
  DateTime? finishedAt;

  Book({
    this.id,
    this.googleId = '',
    required this.title,
    this.author = 'Bilinmeyen yazar',
    this.coverUrl = '',
    this.category = 'Diğer',
    this.pageCount = 0,
    this.currentPage = 0,
    this.rating = 0,
    this.status = ReadStatus.toRead,
    this.note = '',
    DateTime? addedAt,
    this.finishedAt,
  }) : addedAt = addedAt ?? DateTime.now();

  Map<String, Object?> toMap() => {
        'id': id,
        'google_id': googleId,
        'title': title,
        'author': author,
        'cover_url': coverUrl,
        'category': category,
        'page_count': pageCount,
        'current_page': currentPage,
        'rating': rating,
        'status': status.index,
        'note': note,
        'added_at': addedAt.millisecondsSinceEpoch,
        'finished_at': finishedAt?.millisecondsSinceEpoch,
      };

  factory Book.fromMap(Map<String, Object?> m) => Book(
        id: m['id'] as int?,
        googleId: m['google_id'] as String? ?? '',
        title: m['title'] as String,
        author: m['author'] as String? ?? '',
        coverUrl: m['cover_url'] as String? ?? '',
        category: m['category'] as String? ?? 'Diğer',
        pageCount: m['page_count'] as int? ?? 0,
        currentPage: m['current_page'] as int? ?? 0,
        rating: m['rating'] as int? ?? 0,
        status: ReadStatus.values[m['status'] as int? ?? 2],
        note: m['note'] as String? ?? '',
        addedAt: DateTime.fromMillisecondsSinceEpoch(m['added_at'] as int),
        finishedAt: m['finished_at'] == null
            ? null
            : DateTime.fromMillisecondsSinceEpoch(m['finished_at'] as int),
      );
}

/// Google Books arama sonucu (henüz kütüphaneye eklenmemiş).
class BookResult {
  final String googleId;
  final String title;
  final String author;
  final String coverUrl;
  final String category;
  final int pageCount;

  const BookResult({
    required this.googleId,
    required this.title,
    required this.author,
    required this.coverUrl,
    required this.category,
    required this.pageCount,
  });
}
