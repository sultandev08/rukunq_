class RtActivity {
  final String id;
  final String title;
  final String category; // Kerja Bakti, Rapat RT, Sosial
  final DateTime date;
  final String timeRange;
  final String location;
  final String description;

  const RtActivity({
    required this.id,
    required this.title,
    required this.category,
    required this.date,
    required this.timeRange,
    required this.location,
    required this.description,
  });
}