// Presentation layer: summarizes attendance over daily, weekly, and monthly date windows.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../data/attendance_store.dart';
import '../../models/attendance_record.dart';
import '../../models/attendance_status.dart';
import '../../models/student.dart';
import '../../widgets/section_heading.dart';

/// Reporting window choices shown in the Material 3 segmented control.
enum ReportPeriod {
  /// Records from today.
  daily,

  /// Records from today and the previous six calendar days.
  weekly,

  /// Records from today and the previous twenty-nine calendar days.
  monthly;

  /// User-facing label for this reporting window.
  String get label => switch (this) {
    ReportPeriod.daily => 'Daily',
    ReportPeriod.weekly => 'Weekly',
    ReportPeriod.monthly => 'Monthly',
  };

  /// Number of calendar days included in this period.
  int get days => switch (this) {
    ReportPeriod.daily => 1,
    ReportPeriod.weekly => 7,
    ReportPeriod.monthly => 30,
  };
}

/// Shows calculated per-student attendance totals for a selected reporting period.
class ReportsScreen extends StatefulWidget {
  /// Receives the shared store so report numbers stay in sync with teacher changes.
  const ReportsScreen({required this.store, super.key});

  /// Shared application data store.
  final AttendanceStore store;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

/// Owns the selected report period and rebuilds when it changes.
class _ReportsScreenState extends State<ReportsScreen> {
  /// Current report interval; defaults to a useful daily overview.
  ReportPeriod _period = ReportPeriod.daily;

  /// Builds report controls and listens only to shared attendance updates.
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<AttendanceRecord>>(
      valueListenable: widget.store.recordsListenable,
      builder: (context, records, _) {
        final filteredRecords = _recordsForPeriod(records, _period);
        final windowDescription = _windowDescription;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            SectionHeading(
              title: 'Attendance reports',
              subtitle: 'Student summaries for $windowDescription.',
            ),
            const SizedBox(height: 16),
            SegmentedButton<ReportPeriod>(
              segments: ReportPeriod.values
                  .map(
                    (period) => ButtonSegment<ReportPeriod>(
                      value: period,
                      label: Text(period.label),
                    ),
                  )
                  .toList(),
              selected: <ReportPeriod>{_period},
              onSelectionChanged: (selection) {
                setState(() => _period = selection.first);
              },
            ),
            const SizedBox(height: 16),
            _buildSchoolSummary(context, filteredRecords),
            const SizedBox(height: 18),
            for (final student in widget.store.students)
              _buildStudentSummary(context, student, filteredRecords),
          ],
        );
      },
    );
  }

  /// Filters records into a rolling date window ending on the current calendar day.
  List<AttendanceRecord> _recordsForPeriod(
    List<AttendanceRecord> records,
    ReportPeriod period,
  ) {
    final today = _dateOnly(DateTime.now());
    final firstDay = today.subtract(Duration(days: period.days - 1));
    return records.where((record) {
      final date = _dateOnly(record.date);
      return !date.isBefore(firstDay) && !date.isAfter(today);
    }).toList();
  }

  /// Creates the date-window description shown above the report.
  String get _windowDescription => switch (_period) {
    ReportPeriod.daily => 'today',
    ReportPeriod.weekly => 'the last 7 days',
    ReportPeriod.monthly => 'the last 30 days',
  };

  /// Displays schoolwide attendance counts derived from the filtered records.
  Widget _buildSchoolSummary(
    BuildContext context,
    List<AttendanceRecord> records,
  ) {
    final summary = _AttendanceSummary(records);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'School summary',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                Chip(label: Text('Present ${summary.present}')),
                Chip(label: Text('Absent ${summary.absent}')),
                Chip(label: Text('Late ${summary.late}')),
                Chip(
                  label: Text(
                    '${summary.percentage.toStringAsFixed(1)}% attendance',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Builds one student's counts and attendance progress for the chosen period.
  Widget _buildStudentSummary(
    BuildContext context,
    Student student,
    List<AttendanceRecord> records,
  ) {
    final summary = _AttendanceSummary(
      records.where((record) => record.studentId == student.id).toList(),
    );
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(child: Text(student.name.substring(0, 1))),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        student.name,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      Text(
                        student.className,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text('${summary.percentage.toStringAsFixed(0)}%'),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(value: summary.percentage / 100),
            const SizedBox(height: 8),
            Text(
              'Present ${summary.present}  ·  Absent ${summary.absent}  ·  '
              'Late ${summary.late}  ·  ${summary.total} records',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  /// Removes time components so report windows use school calendar dates.
  DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);
}

/// Holds source records and derives report values without storing duplicate totals.
class _AttendanceSummary {
  /// Creates a summary from the exact records included in one report.
  const _AttendanceSummary(this.records);

  /// Records used by each derived count.
  final List<AttendanceRecord> records;

  /// Total record count used as the attendance denominator.
  int get total => records.length;

  /// Number of present entries in the selected records.
  int get present => records
      .where((record) => record.status == AttendanceStatus.present)
      .length;

  /// Number of absent entries in the selected records.
  int get absent => records
      .where((record) => record.status == AttendanceStatus.absent)
      .length;

  /// Number of late entries in the selected records.
  int get late =>
      records.where((record) => record.status == AttendanceStatus.late).length;

  /// Counts both present and late students as having attended.
  double get percentage => total == 0 ? 0 : (present + late) / total * 100;
}
