// Business logic layer: immutable attendance entries with a normalized school date.
import 'attendance_status.dart';

/// One student's attendance outcome for a particular class and calendar date.
class AttendanceRecord {
  /// Creates an attendance entry.
  const AttendanceRecord({
    required this.studentId,
    required this.className,
    required this.date,
    required this.status,
  });

  /// Student identifier that links this entry to the directory.
  final String studentId;

  /// Class where this attendance was recorded.
  final String className;

  /// Calendar date for the record; times are normalized to midnight by the store.
  final DateTime date;

  /// Recorded outcome for the student.
  final AttendanceStatus status;

  /// Creates a copy while preserving every field that is not supplied.
  AttendanceRecord copyWith({
    String? studentId,
    String? className,
    DateTime? date,
    AttendanceStatus? status,
  }) {
    return AttendanceRecord(
      studentId: studentId ?? this.studentId,
      className: className ?? this.className,
      date: date ?? this.date,
      status: status ?? this.status,
    );
  }
}
