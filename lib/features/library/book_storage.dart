import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class BookStorage {
  BookStorage(this._root);

  final Directory _root;

  static Future<BookStorage> open() async {
    final directory = await getApplicationDocumentsDirectory();
    final root = Directory(path.join(directory.path, 'books'));
    if (!await root.exists()) {
      await root.create(recursive: true);
    }
    return BookStorage(root);
  }

  Future<Directory> ensureBookDirectory(String bookId) async {
    final dir = Directory(path.join(_root.path, bookId));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<String?> saveCoverImage({
    required String bookId,
    required Uint8List bytes,
    required String extension,
  }) async {
    final dir = await ensureBookDirectory(bookId);
    final file = File(path.join(dir.path, 'cover.$extension'));
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  Future<String> saveComicPage({
    required String bookId,
    required int index,
    required Uint8List bytes,
    required String extension,
  }) async {
    final dir = await ensureBookDirectory(bookId);
    final pagesDir = Directory(path.join(dir.path, 'pages'));
    if (!await pagesDir.exists()) {
      await pagesDir.create(recursive: true);
    }
    final fileName = 'page_${index.toString().padLeft(4, '0')}.$extension';
    final file = File(path.join(pagesDir.path, fileName));
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }
}
