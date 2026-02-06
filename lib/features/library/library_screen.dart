import 'dart:io';

import 'package:flutter/material.dart';

import '../../domain/models/book.dart';
import 'library_module.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, required this.module});

  final LibraryModule module;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  List<Book> _books = const [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadBooks();
  }

  Future<void> _loadBooks() async {
    final books = await widget.module.fetchLibrary();
    if (!mounted) {
      return;
    }
    setState(() {
      _books = books;
    });
  }

  Future<void> _importBook() async {
    setState(() {
      _loading = true;
    });
    final result = await widget.module.pickAndImportBook();
    if (!mounted) {
      return;
    }
    setState(() {
      _loading = false;
    });
    if (result == null) {
      return;
    }
    await _loadBooks();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Imported ${result.book.title}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Library'),
        actions: [
          IconButton(
            onPressed: _loading ? null : _importBook,
            icon: const Icon(Icons.file_upload_outlined),
            tooltip: 'Import',
          ),
        ],
      ),
      body: _books.isEmpty
          ? const Center(
              child: Text('No local books yet. Tap Import to add one.'),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _books.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final book = _books[index];
                return Card(
                  child: ListTile(
                    leading: _CoverImage(coverImageUrl: book.coverImageUrl),
                    title: Text(book.title),
                    subtitle: Text(book.author),
                    trailing: Text(
                      book.tags.where((tag) => tag.startsWith('format:')).join(', '),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _CoverImage extends StatelessWidget {
  const _CoverImage({this.coverImageUrl});

  final String? coverImageUrl;

  @override
  Widget build(BuildContext context) {
    final coverImageUrl = this.coverImageUrl;
    if (coverImageUrl == null || coverImageUrl.isEmpty) {
      return const CircleAvatar(child: Icon(Icons.menu_book_outlined));
    }
    final file = File(coverImageUrl);
    if (!file.existsSync()) {
      return const CircleAvatar(child: Icon(Icons.menu_book_outlined));
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.file(
        file,
        width: 48,
        height: 48,
        fit: BoxFit.cover,
      ),
    );
  }
}
