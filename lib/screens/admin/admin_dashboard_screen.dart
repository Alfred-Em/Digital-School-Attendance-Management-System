// Presentation layer: displays live school and class attendance summaries for administrators.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../data/attendance_store.dart';
import '../../models/attendance_record.dart';
import '../../models/attendance_status.dart';
import '../../widgets/kpi_card.dart';
import '../../widgets/section_heading.dart';

/// Administrator's real-time overview of student attendance.
class AdminDashboardScreen extends StatelessWidget {
  /// Receives the shared store so saved teacher marks appear immediately.
  const AdminDashboardScreen({required this.store, super.key});

  /// Shared application data store.
  final AttendanceStore store;

  /// Builds live metrics and class breakdown from the notifier's latest value.
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<AttendanceRecord>>(
      valueListenable: store.recordsListenable,
      builder: (context, records, _) {
        final today = DateTime.now();
        final todaysRecords = records
            .where((record) => _isSameDate(record.date, today))
            .toList();
        final present = todaysRecords
            .where((record) => record.status == AttendanceStatus.present)
            .length;
        final absent = todaysRecords
            .where((record) => record.status == AttendanceStatus.absent)
            .length;
        final late = todaysRecords
            .where((record) => record.status == AttendanceStatus.late)
            .length;
        final attendancePercent = todaysRecords.isEmpty
            ? 0.0
            : (present + late) / todaysRecords.length * 100;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            SectionHeading(
              title: 'Good day, Administrator',
              subtitle: 'Live school attendance · ${_formatDate(today)}',
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.28,
              children: [
                KpiCard(
                  title: 'Total students',
                  value: '${store.students.length}',
                  icon: Icons.groups_outlined,
                  color: Theme.of(context).colorScheme.primary,
                ),
                KpiCard(
                  title: 'Present today',
                  value: '$present',
                  icon: Icons.check_circle_outline,
                  color: Colors.green.shade700,
                ),
                KpiCard(
                  title: 'Absent today',
                  value: '$absent',
                  icon: Icons.cancel_outlined,
                  color: Colors.red.shade700,
                ),
                KpiCard(
                  title: 'Late today',
                  value: '$late',
                  icon: Icons.schedule,
                  color: Colors.orange.shade800,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.insights_outlined),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Overall attendance',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Text(
                          '${attendancePercent.toStringAsFixed(1)}%',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(value: attendancePercent / 100),
                    const SizedBox(height: 8),
                    Text(
                      '${present + late} of ${todaysRecords.length} recorded students attended',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            const SectionHeading(
              title: 'Class breakdown',
              subtitle: 'Attendance by class for today.',
            ),
            const SizedBox(height: 10),
            for (final className in store.classNames)
              _ClassAttendanceCard(
                className: className,
                studentsInClass: store.students
                    .where((student) => student.className == className)
                    .length,
                records: todaysRecords
                    .where((record) => record.className == className)
                    .toList(),
              ),
          ],
        );
      },
    );
  }

  /// Compares calendar dates while intentionally ignoring time components.
  bool _isSameDate(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;

  /// Formats a date for the dashboard's subtitle.
  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}

/// Displays the derived present, absent, and late counts for one class.
class _ClassAttendanceCard extends StatelessWidget {
  /// Creates one class summary card.
  const _ClassAttendanceCard({
    required this.className,
    required this.studentsInClass,
    required this.records,
  });

  /// Class title displayed in the card.
  final String className;

  /// Number of enrolled students for the completion indicator.
  final int studentsInClass;

  /// Today's attendance records for this class.
  final List<AttendanceRecord> records;

  /// Computes each category directly from records instead of storing duplicate totals.
  int get _present => records
      .where((record) => record.status == AttendanceStatus.present)
      .length;

  /// Computes absent records from the current class records.
  int get _absent => records
      .where((record) => record.status == AttendanceStatus.absent)
      .length;

  /// Computes late records from the current class records.
  int get _late =>
      records.where((record) => record.status == AttendanceStatus.late).length;

  /// Builds the class attendance progress and status chips.
  @override
  Widget build(BuildContext context) {
    final completion = studentsInClass == 0
        ? 0.0
        : records.length / studentsInClass;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    className,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text('${records.length}/$studentsInClass recorded'),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(value: completion.clamp(0.0, 1.0)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                Chip(label: Text('Present $_present')),
                Chip(label: Text('Absent $_absent')),
                Chip(label: Text('Late $_late')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
