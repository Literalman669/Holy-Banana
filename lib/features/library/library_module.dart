import '../../data/local/local_persistence.dart';
import '../../domain/models/book.dart';
import '../../domain/models/chapter.dart';
import 'book_importer.dart';
import 'book_storage.dart';

class LibraryModule {
  LibraryModule({required this.persistence, required this.importer});

  final LocalPersistence persistence;
  final BookImporter importer;

  final String description =
      'Import books, parse metadata, and keep the library catalog up to date.';

  static Future<LibraryModule> bootstrap({required LocalPersistence persistence}) async {
    final storage = await BookStorage.open();
    return LibraryModule(
      persistence: persistence,
      importer: BookImporter(storage: storage),
    );
  }

  Future<void> importBook(Book book) async {
    await persistence.saveBook(book);
  }

  Future<BookImportResult?> pickAndImportBook() async {
    final result = await importer.pickAndImport();
    if (result == null) {
      return null;
    }
    await persistence.saveBook(result.book);
    await persistence.saveChapters(result.chapters);
    return result;
  }

  Future<void> importParsedBook({
    required Book book,
    required List<Chapter> chapters,
  }) async {
    await persistence.saveBook(book);
    await persistence.saveChapters(chapters);
  }

  Future<List<Book>> fetchLibrary() async {
    return persistence.fetchBooks();
  }
}
