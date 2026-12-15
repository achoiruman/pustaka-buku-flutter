import 'dart:math';

import 'package:flutter/material.dart';

import '../models/book.dart';
import '../services/book_service.dart';
import 'book_detail_page.dart';

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  static const _topics = [
    'fantasy',
    'adventure',
    'history',
    'science',
    'philosophy',
    'romance',
    'mystery',
    'art',
    'poetry',
    'technology',
    'cooking',
    'travel',
  ];

  final _service = BookService();
  final _controller = TextEditingController();
  final _random = Random();

  String _query = ''; // kosong = tampilan rekomendasi
  String _topic = '';
  late Future<List<Book>> _books;

  bool get _isHome => _query.isEmpty;

  @override
  void initState() {
    super.initState();
    _topic = _pickTopic();
    _books = _load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _pickTopic() => _topics[_random.nextInt(_topics.length)];

  Future<List<Book>> _load() => _isHome
      ? _service.randomBooks(_topic)
      : _service.searchBooks(_query);

  void _search() {
    final q = _controller.text.trim();
    FocusScope.of(context).unfocus();
    setState(() {
      _query = q;
      if (q.isEmpty) _topic = _pickTopic(); // kembali ke rekomendasi
      _books = _load();
    });
  }

  void _shuffle() {
    setState(() {
      _topic = _pickTopic();
      _books = _load();
    });
  }

  void _reload() {
    setState(() {
      _books = _load();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pustaka Buku')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: 'Cari judul atau penulis',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  tooltip: 'Cari',
                  onPressed: _search,
                ),
              ),
            ),
          ),
          if (_isHome)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Rekomendasi: $_topic',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _shuffle,
                    icon: const Icon(Icons.shuffle),
                    label: const Text('Acak lagi'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: FutureBuilder<List<Book>>(
              future: _books,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) return _errorView();
                final items = snapshot.data ?? [];
                if (items.isEmpty) return _emptyView();
                return _bookGrid(items);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off, size: 48),
            const SizedBox(height: 12),
            const Text(
              'Tidak dapat memuat data.\nPeriksa koneksi internet Anda.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _reload,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          _isHome
              ? 'Belum ada rekomendasi.\nCoba tekan "Acak lagi".'
              : 'Buku untuk "$_query" tidak ditemukan.\nCoba kata kunci lain.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _bookGrid(List<Book> items) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        mainAxisExtent: 300,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: items.length,
      itemBuilder: (context, i) => _bookCard(items[i]),
    );
  }

  Widget _bookCard(Book book) {
    final coverUrl = book.coverUrl('M');
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => BookDetailPage(book: book)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: coverUrl == null
                  ? const Icon(Icons.menu_book, size: 48)
                  : Image.network(
                      coverUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.broken_image, size: 48),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    book.authorText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(book.firstPublishYear?.toString() ?? '-'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}