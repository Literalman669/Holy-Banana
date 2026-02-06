import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:epubx/epubx.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as path;
import 'package:pdf_text/pdf_text.dart';
import 'package:unrar_file/unrar_file.dart';

import '../../domain/models/book.dart';
import '../../domain/models/chapter.dart';
import 'book_storage.dart';

class BookImportResult {
  BookImportResult({required this.book, required this.chapters});

  final Book book;
  final List<Chapter> chapters;
}

class BookImporter {
  BookImporter({required BookStorage storage}) : _storage = storage;

  final BookStorage _storage;
  final Random _random = Random();

  static const _novelExtensions = ['epub', 'pdf', 'txt'];
  static const _comicExtensions = ['cbz', 'cbr'];

  Future<BookImportResult?> pickAndImport() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: [..._novelExtensions, ..._comicExtensions],
      withData: false,
    );
    final file = result?.files.single;
    if (file == null || file.path == null) {
      return null;
    }
    return importFile(file);
  }

  Future<BookImportResult> importFile(PlatformFile file) async {
    final extension = path.extension(file.name).replaceFirst('.', '').toLowerCase();
    switch (extension) {
      case 'epub':
        return _importEpub(file);
      case 'pdf':
        return _importPdf(file);
      case 'txt':
        return _importTxt(file);
      case 'cbz':
        return _importCbz(file);
      case 'cbr':
        return _importCbr(file);
      default:
        throw UnsupportedError('Unsupported file type: $extension');
    }
  }

  Future<BookImportResult> _importEpub(PlatformFile file) async {
    final bytes = await File(file.path!).readAsBytes();
    final epubBook = await EpubReader.readBook(bytes);
    final bookId = _makeId('book');
    final title = _fallbackTitle(epubBook.Title, file.name);
    final author = _fallbackAuthor(epubBook.Author);
    final coverImage = epubBook.CoverImage;
    final coverPath = coverImage == null
        ? null
        : await _storage.saveCoverImage(
            bookId: bookId,
            bytes: Uint8List.fromList(coverImage.Content),
            extension: _extensionFromContentType(coverImage.ContentType),
          );
    final chapters = <Chapter>[];
    var position = 0;
    for (final chapter in epubBook.Chapters ?? <EpubChapter>[]) {
      position = _appendEpubChapter(
        bookId: bookId,
        chapter: chapter,
        position: position,
        chapters: chapters,
      );
    }
    if (chapters.isEmpty) {
      chapters.add(
        Chapter(
          id: _makeId('chapter'),
          bookId: bookId,
          title: 'Chapter 1',
          position: 1,
          content: epubBook.Content?.AllContent ?? '',
        ),
      );
    }
    final book = Book(
      id: bookId,
      title: title,
      author: author,
      language: epubBook.Schema?.Package?.Metadata?.Language ?? 'en',
      tags: const ['local', 'novel', 'format:epub'],
      chapters: const [],
      coverImageUrl: coverPath,
      lastUpdated: DateTime.now(),
    );
    return BookImportResult(book: book, chapters: chapters);
  }

  Future<BookImportResult> _importPdf(PlatformFile file) async {
    final bookId = _makeId('book');
    final doc = await PDFDoc.fromPath(file.path!);
    final title = _fallbackTitle(doc.title, file.name);
    final author = _fallbackAuthor(doc.author);
    final chapters = <Chapter>[];
    final pageCount = doc.length;
    for (var index = 1; index <= pageCount; index++) {
      final page = await doc.pageAt(index);
      final content = await page.text;
      chapters.add(
        Chapter(
          id: _makeId('chapter'),
          bookId: bookId,
          title: 'Page $index',
          position: index,
          content: content,
        ),
      );
    }
    final book = Book(
      id: bookId,
      title: title,
      author: author,
      language: 'en',
      tags: const ['local', 'novel', 'format:pdf'],
      chapters: const [],
      coverImageUrl: null,
      lastUpdated: DateTime.now(),
    );
    return BookImportResult(book: book, chapters: chapters);
  }

  Future<BookImportResult> _importTxt(PlatformFile file) async {
    final bookId = _makeId('book');
    final content = await File(file.path!).readAsString();
    final sections = content.split(RegExp(r'\n{2,}'));
    final chapters = <Chapter>[];
    if (sections.length > 1) {
      for (var index = 0; index < sections.length; index++) {
        chapters.add(
          Chapter(
            id: _makeId('chapter'),
            bookId: bookId,
            title: 'Section ${index + 1}',
            position: index + 1,
            content: sections[index].trim(),
          ),
        );
      }
    } else {
      chapters.add(
        Chapter(
          id: _makeId('chapter'),
          bookId: bookId,
          title: 'Chapter 1',
          position: 1,
          content: content,
        ),
      );
    }
    final title = _fallbackTitle(null, file.name);
    final book = Book(
      id: bookId,
      title: title,
      author: 'Unknown Author',
      language: 'en',
      tags: const ['local', 'novel', 'format:txt'],
      chapters: const [],
      coverImageUrl: null,
      lastUpdated: DateTime.now(),
    );
    return BookImportResult(book: book, chapters: chapters);
  }

  Future<BookImportResult> _importCbz(PlatformFile file) async {
    final bytes = await File(file.path!).readAsBytes();
    final archive = ZipDecoder().decodeBytes(bytes);
    return _importComicArchive(
      bookId: _makeId('book'),
      fileName: file.name,
      entries: archive.files,
      formatTag: 'format:cbz',
    );
  }

  Future<BookImportResult> _importCbr(PlatformFile file) async {
    final bookId = _makeId('book');
    final tempDir = await Directory.systemTemp.createTemp('cbr_$bookId');
    try {
      await UnrarFile.extractRarArchive(file.path!, tempDir.path);
      final entries = await _collectFilesFromDirectory(tempDir);
      return _importComicArchive(
        bookId: bookId,
        fileName: file.name,
        entries: entries,
        formatTag: 'format:cbr',
      );
    } finally {
      await tempDir.delete(recursive: true);
    }
  }

  Future<List<FileSystemEntity>> _collectFilesFromDirectory(Directory dir) async {
    final entries = <FileSystemEntity>[];
    await for (final entity in dir.list(recursive: true)) {
      if (entity is File) {
        entries.add(entity);
      }
    }
    return entries;
  }

  Future<BookImportResult> _importComicArchive({
    required String bookId,
    required String fileName,
    required List<dynamic> entries,
    required String formatTag,
  }) async {
    final images = entries.where((entry) {
      final name = entry is ArchiveFile ? entry.name : (entry as File).path;
      return _isImageFile(name);
    }).toList()
      ..sort((a, b) {
        final nameA = a is ArchiveFile ? a.name : (a as File).path;
        final nameB = b is ArchiveFile ? b.name : (b as File).path;
        return nameA.compareTo(nameB);
      });
    final chapters = <Chapter>[];
    for (var index = 0; index < images.length; index++) {
      final entry = images[index];
      final name = entry is ArchiveFile ? entry.name : (entry as File).path;
      final extension = _extensionFromFilename(name);
      final bytes = entry is ArchiveFile
          ? Uint8List.fromList(entry.content as List<int>)
          : await (entry as File).readAsBytes();
      final pagePath = await _storage.saveComicPage(
        bookId: bookId,
        index: index + 1,
        bytes: bytes,
        extension: extension,
      );
      chapters.add(
        Chapter(
          id: _makeId('chapter'),
          bookId: bookId,
          title: 'Page ${index + 1}',
          position: index + 1,
          content: pagePath,
        ),
      );
    }
    final book = Book(
      id: bookId,
      title: _fallbackTitle(null, fileName),
      author: 'Unknown Author',
      language: 'en',
      tags: ['local', 'comic', formatTag],
      chapters: const [],
      coverImageUrl: chapters.isEmpty ? null : chapters.first.content,
      lastUpdated: DateTime.now(),
    );
    return BookImportResult(book: book, chapters: chapters);
  }

  int _appendEpubChapter({
    required String bookId,
    required EpubChapter chapter,
    required int position,
    required List<Chapter> chapters,
  }) {
    final text = (chapter.TextContent ?? _stripHtml(chapter.HtmlContent ?? '')).trim();
    if (text.isNotEmpty) {
      chapters.add(
        Chapter(
          id: _makeId('chapter'),
          bookId: bookId,
          title: chapter.Title?.trim().isNotEmpty == true
              ? chapter.Title!.trim()
              : 'Chapter ${position + 1}',
          position: position + 1,
          content: text,
        ),
      );
      position += 1;
    }
    for (final sub in chapter.SubChapters ?? <EpubChapter>[]) {
      position = _appendEpubChapter(
        bookId: bookId,
        chapter: sub,
        position: position,
        chapters: chapters,
      );
    }
    return position;
  }

  String _stripHtml(String html) {
    return html.replaceAll(RegExp(r'<[^>]+>'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  String _makeId(String prefix) {
    return '$prefix-${DateTime.now().microsecondsSinceEpoch}-${_random.nextInt(10000)}';
  }

  String _fallbackTitle(String? title, String fileName) {
    final trimmed = title?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      return trimmed;
    }
    return path.basenameWithoutExtension(fileName);
  }

  String _fallbackAuthor(String? author) {
    final trimmed = author?.trim();
    if (trimmed != null && trimmed.isNotEmpty) {
      return trimmed;
    }
    return 'Unknown Author';
  }

  String _extensionFromContentType(String? contentType) {
    if (contentType == null) {
      return 'jpg';
    }
    if (contentType.contains('png')) {
      return 'png';
    }
    if (contentType.contains('webp')) {
      return 'webp';
    }
    return 'jpg';
  }

  bool _isImageFile(String name) {
    final extension = _extensionFromFilename(name);
    return ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(extension);
  }

  String _extensionFromFilename(String name) {
    return path.extension(name).replaceFirst('.', '').toLowerCase();
  }
}
