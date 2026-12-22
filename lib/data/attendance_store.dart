// Data layer: owns the seeded in-memory attendance data and publishes safe updates.
import 'package:flutter/foundation.dart';

import '../models/attendance_record.dart';
import '../models/attendance_status.dart';
import '../models/student.dart';

/// Single source of truth for students and attendance records during this app run.
class AttendanceStore {
  /// Creates sample Tanzanian students and two weeks of attendance history.
  AttendanceStore() : _records = ValueNotifier(_createSeedRecords(_students));

  /// Sample class list used by teacher selectors and admin class summaries.
  static const List<String> classes = <String>['Form 1A', 'Form 1B', 'Form 2A'];

  /// Realistic school directory shared by all screens.
  static const List<Student> _students = <Student>[
    Student(id: 's01', name: 'Amina Mwakalinga', className: 'Form 1A'),
    Student(id: 's02', name: 'Baraka Mushi', className: 'Form 1A'),
    Student(id: 's03', name: 'Neema Joseph', className: 'Form 1A'),
    Student(id: 's04', name: 'Peter Mhando', className: 'Form 1A'),
    Student(id: 's05', name: 'Rehema Nyerere', className: 'Form 1B'),
    Student(id: 's06', name: 'Juma Mwinyi', className: 'Form 1B'),
    Student(id: 's07', name: 'Zawadi Kweka', className: 'Form 1B'),
    Student(id: 's08', name: 'Daudi Mwakipesile', className: 'Form 1B'),
    Student(id: 's09', name: 'Upendo Mrema', className: 'Form 2A'),
    Student(id: 's10', name: 'Kelvin Msuya', className: 'Form 2A'),
    Student(id: 's11', name: 'Halima Shabani', className: 'Form 2A'),
    Student(id: 's12', name: 'Emmanuel Magesa', className: 'Form 2A'),
  ];

  /// Holds the list notifier so consumers can rebuild only when records change.
  final ValueNotifier<List<AttendanceRecord>> _records;

  /// Read-only student list; callers cannot replace the shared directory.
  List<Student> get students => _students;

  /// Read-only access to the notifier for ValueListenableBuilder widgets.
  ValueListenable<List<AttendanceRecord>> get recordsListenable => _records;

  /// Current immutable attendance list.
  List<AttendanceRecord> get records => _records.value;

  /// Class names represented in the student directory.
  List<String> get classNames => classes;

  /// Finds one student's record for a particular class and calendar date.
  AttendanceRecord? recordFor({
    required String studentId,
    required String className,
    required DateTime date,
  }) {
    final normalizedDate = _dateOnly(date);
    for (final record in records) {
      if (record.studentId == studentId &&
          record.className == className &&
          _dateOnly(record.date) == normalizedDate) {
        return record;
      }
    }
    return null;
  }

  /// Replaces all records for one class and date with the teacher's submitted marks.
  void saveAttendance({
    required String className,
    required DateTime date,
    required Map<String, AttendanceStatus> marks,
  }) {
    final normalizedDate = _dateOnly(date);
    final updatedRecords = records
        .where(
          (record) =>
              record.className != className ||
              _dateOnly(record.date) != normalizedDate,
        )
        .toList();

    for (final student in students.where(
      (item) => item.className == className,
    )) {
      updatedRecords.add(
        AttendanceRecord(
          studentId: student.id,
          className: className,
          date: normalizedDate,
          status: marks[student.id] ?? AttendanceStatus.present,
        ),
      );
    }
    _records.value = List<AttendanceRecord>.unmodifiable(updatedRecords);
  }

  /// Frees the notifier when the root application is disposed.
  void dispose() {
    _records.dispose();
  }

  /// Makes a date-only value so records compare consistently across time zones.
  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  /// Generates varied outcomes for each of the previous fourteen calendar days.
  static List<AttendanceRecord> _createSeedRecords(List<Student> students) {
    final today = _dateOnly(DateTime.now());
    final seeded = <AttendanceRecord>[];
    for (var daysAgo = 0; daysAgo < 14; daysAgo++) {
      final date = today.subtract(Duration(days: daysAgo));
      for (
        var studentIndex = 0;
        studentIndex < students.length;
        studentIndex++
      ) {
        final student = students[studentIndex];
        final outcome = (studentIndex * 3 + daysAgo * 2) % 13;
        final status = outcome == 0
            ? AttendanceStatus.absent
            : outcome == 1 || outcome == 6
            ? AttendanceStatus.late
            : AttendanceStatus.present;
        seeded.add(
          AttendanceRecord(
            studentId: student.id,
            className: student.className,
            date: date,
            status: status,
          ),
        );
      }
    }
    return List<AttendanceRecord>.unmodifiable(seeded);
  }
}
