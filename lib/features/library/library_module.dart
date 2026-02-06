import '../../data/local/local_persistence.dart';
import '../../domain/models/book.dart';

class LibraryModule {
  LibraryModule({required this.persistence});

  final LocalPersistence persistence;

  final String description =
      'Import books, enrich metadata, and keep the library catalog up to date.';

  static LibraryModule bootstrap({required LocalPersistence persistence}) {
    return LibraryModule(persistence: persistence);
  }

  Future<void> importBook(Book book) async {
    await persistence.saveBook(book);
  }

  Future<List<Book>> fetchLibrary() async {
    return persistence.fetchBooks();
  }
}
