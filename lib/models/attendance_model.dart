class AttendanceRecord {
  final String id;
  final String activityId;
  final String? residentId;
  final String residentName;
  final String houseAddress;
  final String checkInTime;
  final bool isPresent;

  const AttendanceRecord({
    required this.id,
    required this.activityId,
    this.residentId,
    required this.residentName,
    required this.houseAddress,
    required this.checkInTime,
    this.isPresent = true,
  });
}