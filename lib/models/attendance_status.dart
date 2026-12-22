// Business logic layer: defines attendance outcomes and their display labels.
/// An attendance outcome that can be recorded for a student.
enum AttendanceStatus {
  /// The student arrived and attended the lesson.
  present,

  /// The student did not attend the lesson.
  absent,

  /// The student attended after the lesson began.
  late;

  /// Returns the label displayed in buttons, chips, and reports.
  String get label => switch (this) {
    AttendanceStatus.present => 'Present',
    AttendanceStatus.absent => 'Absent',
    AttendanceStatus.late => 'Late',
  };
}
