import 'package:flutter/material.dart';

import '../models/book.dart';
import '../services/book_service.dart';

class BookDetailPage extends StatefulWidget {
  final Book book;
  const BookDetailPage({super.key, required this.book});

  @override
  State<BookDetailPage> createState() => _BookDetailPageState();
}

class _BookDetailPageState extends State<BookDetailPage> {
  final _service = BookService();
  late Future<String?> _description;

  @override
  void initState() {
    super.initState();
    _description = _service.fetchDescription(widget.book.key);
  }

  void _reload() {
    setState(() {
      _description = _service.fetchDescription(widget.book.key);
    });
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final coverUrl = book.coverUrl('L');
    return Scaffold(
      appBar: AppBar(
        title: Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: SizedBox(
              height: 280,
              child: coverUrl == null
                  ? const Icon(Icons.menu_book, size: 96)
                  : Image.network(
                      coverUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const Icon(Icons.broken_image, size: 96),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Text(book.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            book.authorText,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Text('Terbit pertama: ${book.firstPublishYear ?? '-'}'),
          Text('Jumlah edisi: ${book.editionCount}'),
          const SizedBox(height: 16),
          Text('Deskripsi', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          FutureBuilder<String?>(
            future: _description,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const LinearProgressIndicator();
              }
              if (snapshot.hasError) {
                return Row(
                  children: [
                    const Expanded(
                      child: Text('Deskripsi tidak dapat dimuat.'),
                    ),
                    TextButton(
                      onPressed: _reload,
                      child: const Text('Coba lagi'),
                    ),
                  ],
                );
              }
              return Text(
                snapshot.data ?? 'Belum ada deskripsi untuk buku ini.',
              );
            },
          ),
        ],
      ),
    );
  }
}