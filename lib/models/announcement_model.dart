class Announcement {
  final String id;
  final String title;
  final String category; // Penting, Kegiatan, Keuangan, Info
  final String content;
  final bool isImportant;
  final String author;
  final DateTime createdAt;

  const Announcement({
    required this.id,
    required this.title,
    required this.category,
    required this.content,
    required this.isImportant,
    required this.author,
    required this.createdAt,
  });
}