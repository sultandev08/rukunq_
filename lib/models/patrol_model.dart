enum PatrolStatus { completed, tonight, scheduled }

class PatrolSchedule {
  final String id;
  final String dayName;
  final String dateLabel;
  final List<String> officers;
  final PatrolStatus status;

  const PatrolSchedule({
    required this.id,
    required this.dayName,
    required this.dateLabel,
    required this.officers,
    required this.status,
  });

  String get statusLabel {
    switch (status) {
      case PatrolStatus.completed:
        return 'Selesai';
      case PatrolStatus.tonight:
        return 'Malam Ini';
      case PatrolStatus.scheduled:
        return 'Terjadwal';
    }
  }
}