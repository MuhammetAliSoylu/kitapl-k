import 'dart:convert';

import 'package:http/http.dart' as http;

import 'config.dart';
import 'models.dart';

const _categoryTr = {
  'fiction': 'Kurgu',
  'juvenile fiction': 'Çocuk Kurgu',
  'biography & autobiography': 'Biyografi',
  'history': 'Tarih',
  'philosophy': 'Felsefe',
  'psychology': 'Psikoloji',
  'science': 'Bilim',
  'religion': 'Din',
  'poetry': 'Şiir',
  'self-help': 'Kişisel Gelişim',
  'business & economics': 'İş ve Ekonomi',
  'computers': 'Bilgisayar',
  'drama': 'Tiyatro',
  'literary criticism': 'Edebi Eleştiri',
  'literary collections': 'Edebiyat',
  'comics & graphic novels': 'Çizgi Roman',
  'humor': 'Mizah',
  'travel': 'Gezi',
  'cooking': 'Yemek',
  'art': 'Sanat',
  'education': 'Eğitim',
  'social science': 'Sosyal Bilimler',
  'political science': 'Siyaset',
  'young adult fiction': 'Genç Kurgu',
  'foreign language study': 'Yabancı Dil',
  'body, mind & spirit': 'Ruh ve Zihin',
};

String _mapCategory(String raw) {
  final first = raw.split('/').first.trim();
  return _categoryTr[first.toLowerCase()] ?? first;
}

class BooksApiException implements Exception {
  final String message;
  BooksApiException(this.message);
  @override
  String toString() => message;
}

class BooksApi {
  static Future<List<BookResult>> search(String query) async {
    final uri = Uri.https('www.googleapis.com', '/books/v1/volumes', {
      'q': query,
      'maxResults': '20',
      'printType': 'books',
      'key': googleBooksApiKey,
    });
    final http.Response res;
    try {
      res = await http.get(uri).timeout(const Duration(seconds: 15));
    } catch (_) {
      throw BooksApiException(
          'Bağlantı kurulamadı. İnternet bağlantını kontrol et.');
    }
    if (res.statusCode == 429) {
      throw BooksApiException(
          'Google Books günlük arama kotası doldu. Daha sonra tekrar dene.');
    }
    if (res.statusCode != 200) {
      throw BooksApiException(
          'Google Books yanıt vermedi (hata ${res.statusCode}).');
    }
    final json = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final items = (json['items'] as List?) ?? const [];
    final out = <BookResult>[];
    for (final it in items) {
      final v = (it['volumeInfo'] as Map?)?.cast<String, dynamic>();
      if (v == null || v['title'] == null) continue;
      final authors = (v['authors'] as List?)?.cast<String>() ?? const [];
      final cats = (v['categories'] as List?)?.cast<String>() ?? const [];
      var cover = ((v['imageLinks'] as Map?)?['thumbnail'] as String?) ?? '';
      cover = cover.replaceFirst('http://', 'https://');
      out.add(BookResult(
        googleId: it['id'] as String? ?? '',
        title: v['title'] as String,
        author: authors.isEmpty ? 'Bilinmeyen yazar' : authors.join(', '),
        coverUrl: cover,
        category: cats.isEmpty ? 'Diğer' : _mapCategory(cats.first),
        pageCount: (v['pageCount'] as num?)?.toInt() ?? 0,
      ));
    }
    return out;
  }
}
