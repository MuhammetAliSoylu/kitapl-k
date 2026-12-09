import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'models.dart';

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Uygulamanın tek veri kaynağı (SQLite + bellek içi önbellek).
class Store extends ChangeNotifier {
  Store._();
  static final Store instance = Store._();

  late Database _db;
  List<Book> books = [];
  Map<String, int> pageLog = {}; // gün -> okunan sayfa

  Future<void> init() async {
    _db = await openDatabase(
      p.join(await getDatabasesPath(), 'kitaplik.db'),
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''CREATE TABLE books(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          google_id TEXT, title TEXT NOT NULL, author TEXT, cover_url TEXT,
          category TEXT, page_count INTEGER, current_page INTEGER,
          rating INTEGER, status INTEGER, note TEXT,
          added_at INTEGER, finished_at INTEGER)''');
        await db.execute(
            'CREATE TABLE page_log(day TEXT PRIMARY KEY, pages INTEGER)');
      },
    );
    await _reload();
  }

  Future<void> _reload() async {
    final rows = await _db.query('books', orderBy: 'added_at DESC');
    books = rows.map(Book.fromMap).toList();
    final logs = await _db.query('page_log');
    pageLog = {for (final r in logs) r['day'] as String: r['pages'] as int};
    notifyListeners();
  }

  Future<void> _addPages(int delta) async {
    if (delta <= 0) return;
    final k = dayKey(DateTime.now());
    final cur = pageLog[k] ?? 0;
    pageLog[k] = cur + delta;
    await _db.insert('page_log', {'day': k, 'pages': cur + delta},
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // ---- Ekleme / güncelleme ----
  bool hasGoogleId(String id) => books.any((b) => b.googleId == id);

  Future<void> addFromResult(BookResult r, ReadStatus status) async {
    final b = Book(
      googleId: r.googleId,
      title: r.title,
      author: r.author,
      coverUrl: r.coverUrl,
      category: r.category,
      pageCount: r.pageCount,
      status: status,
    );
    if (status == ReadStatus.read) {
      b.currentPage = r.pageCount;
      b.finishedAt = DateTime.now();
    }
    b.id = await _db.insert('books', b.toMap());
    await _reload();
  }

  /// [oldPage] kitabın kaydedilmeden önceki sayfası (günlük sayfa grafiği için).
  Future<void> save(Book b, {int? oldPage}) async {
    final before = oldPage ?? books.firstWhere((x) => x.id == b.id).currentPage;
    if (b.pageCount > 0 && b.currentPage > b.pageCount) {
      b.currentPage = b.pageCount;
    }
    if (b.status == ReadStatus.read) {
      if (b.pageCount > 0) b.currentPage = b.pageCount;
      b.finishedAt ??= DateTime.now();
    } else {
      b.finishedAt = null;
    }
    await _addPages(b.currentPage - before);
    await _db.update('books', b.toMap(), where: 'id = ?', whereArgs: [b.id]);
    await _reload();
  }

  Future<void> setPage(Book b, int page) async {
    final old = b.currentPage;
    b.currentPage = page < 0 ? 0 : page;
    if (b.pageCount > 0 && b.currentPage >= b.pageCount) {
      b.status = ReadStatus.read;
    } else if (b.status == ReadStatus.toRead && page > 0) {
      b.status = ReadStatus.reading;
    }
    await save(b, oldPage: old);
  }

  Future<void> delete(Book b) async {
    await _db.delete('books', where: 'id = ?', whereArgs: [b.id]);
    await _reload();
  }

  // ---- İstatistikler ----
  List<Book> byStatus(ReadStatus s) =>
      books.where((b) => b.status == s).toList();

  Map<String, int> get genreCounts {
    final m = <String, int>{};
    for (final b in byStatus(ReadStatus.read)) {
      m[b.category] = (m[b.category] ?? 0) + 1;
    }
    return m;
  }

  String? get favoriteGenre =>
      _top(Map.of(genreCounts)..remove('Diğer'));

  /// 1..5 yıldız için kitap sayıları.
  List<int> get ratingCounts =>
      [for (var r = 1; r <= 5; r++) books.where((b) => b.rating == r).length];

  Future<void> resetAll() async {
    await _db.delete('books');
    await _db.delete('page_log');
    await _reload();
  }

  Map<String, int> get authorCounts {
    final m = <String, int>{};
    for (final b in byStatus(ReadStatus.read)) {
      m[b.author] = (m[b.author] ?? 0) + 1;
    }
    return m;
  }

  String? get favoriteAuthor => _top(authorCounts);

  String? _top(Map<String, int> m) {
    if (m.isEmpty) return null;
    return (m.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
        .first
        .key;
  }

  /// Son [n] ayda bitirilen kitap sayısı (eskiden yeniye).
  List<MapEntry<DateTime, int>> monthlyRead([int n = 6]) {
    final now = DateTime.now();
    final out = <MapEntry<DateTime, int>>[];
    for (var i = n - 1; i >= 0; i--) {
      final m = DateTime(now.year, now.month - i, 1);
      final c = byStatus(ReadStatus.read)
          .where((b) =>
              b.finishedAt != null &&
              b.finishedAt!.year == m.year &&
              b.finishedAt!.month == m.month)
          .length;
      out.add(MapEntry(m, c));
    }
    return out;
  }

  /// Son [n] günün okunan sayfa sayısı (eskiden yeniye).
  List<MapEntry<DateTime, int>> dailyPages([int n = 14]) {
    final now = DateTime.now();
    return [
      for (var i = n - 1; i >= 0; i--)
        () {
          final d = DateTime(now.year, now.month, now.day - i);
          return MapEntry(d, pageLog[dayKey(d)] ?? 0);
        }()
    ];
  }

  int get totalPagesRead =>
      byStatus(ReadStatus.read).fold(0, (s, b) => s + b.pageCount) +
      byStatus(ReadStatus.reading).fold(0, (s, b) => s + b.currentPage);

  double? get averageRating {
    final rated = books.where((b) => b.rating > 0).toList();
    if (rated.isEmpty) return null;
    return rated.fold(0, (s, b) => s + b.rating) / rated.length;
  }
}
