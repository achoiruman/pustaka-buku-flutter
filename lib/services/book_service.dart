import 'dart:math';
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

import '../models/book.dart';

class BookService {
  static const _host = 'openlibrary.org';
  static const _timeout = Duration(seconds: 15);

  // Open Library meminta aplikasi memperkenalkan diri lewat User-Agent.
  // Browser (web) melarang header ini, jadi hanya dikirim di Android/iOS.
  Map<String, String> get _headers => kIsWeb
      ? const {}
      : const {'User-Agent': 'PustakaBuku/1.0 (cqotada@gmail.com)'};

Future<List<Book>> searchBooks(
    String query, {
    int limit = 20,
    int page = 1,
  }) async {
    final uri = Uri.https(_host, '/search.json', {
      'q': query,
      'limit': '$limit',
      'page': '$page',
      'fields':
          'key,title,author_name,first_publish_year,cover_i,edition_count',
    });
    final r = await http.get(uri, headers: _headers).timeout(_timeout);
    if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode}');
    final data =
        jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
    final docs = (data['docs'] as List?) ?? const [];
    return docs
        .map((e) => Book.fromJson(e as Map<String, dynamic>))
        .toList();
  }
  /// Buku rekomendasi: topik tertentu, halaman hasil diacak (1-5).
  Future<List<Book>> randomBooks(String topic, {int limit = 24}) {
    final page = Random().nextInt(5) + 1;
    return searchBooks(topic, limit: limit, page: page);
  }
  /// Mengambil deskripsi dari detail work, misalnya key = /works/OL27448W
  Future<String?> fetchDescription(String workKey) async {
    final uri = Uri.https(_host, '$workKey.json');
    final r = await http.get(uri, headers: _headers).timeout(_timeout);
    if (r.statusCode != 200) throw Exception('HTTP ${r.statusCode}');
    final data =
        jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
    final d = data['description'];
    if (d is String) return d;
    if (d is Map) return d['value']?.toString();
    return null;
  }
}