class Progress {
  Progress({
    required this.bookId,
    required this.chapterId,
    required this.percent,
    required this.lastReadAt,
  });

  final String bookId;
  final String chapterId;
  final double percent;
  final DateTime lastReadAt;
}
