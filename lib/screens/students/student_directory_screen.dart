// Presentation layer: provides searchable student profiles and their saved attendance history.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../data/attendance_store.dart';
import '../../models/attendance_record.dart';
import '../../models/attendance_status.dart';
import '../../models/student.dart';
import '../../widgets/section_heading.dart';

/// Searchable directory; selecting a row opens the student's attendance history.
class StudentDirectoryScreen extends StatefulWidget {
  /// Receives the shared data store used by the list and detail pages.
  const StudentDirectoryScreen({required this.store, super.key});

  /// Shared application data store.
  final AttendanceStore store;

  @override
  State<StudentDirectoryScreen> createState() => _StudentDirectoryScreenState();
}

/// Manages the search query and releases its controller when the page is removed.
class _StudentDirectoryScreenState extends State<StudentDirectoryScreen> {
  /// Search field controller lets the list react to text changes.
  final TextEditingController _searchController = TextEditingController();

  /// Releases the search controller so its resources are not retained.
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Builds a filtered directory with list rows that navigate to history details.
  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final students = widget.store.students
        .where(
          (student) =>
              student.name.toLowerCase().contains(query) ||
              student.className.toLowerCase().contains(query),
        )
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionHeading(
                title: 'Student directory',
                subtitle: 'Search by student name or class and view attendance history.',
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search students or classes',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.close),
                        ),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ],
          ),
        ),
        Expanded(
          child: students.isEmpty
              ? const Center(child: Text('No students match your search.'))
              : ListView.builder(
                  itemCount: students.length,
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemBuilder: (context, index) {
                    final student = students[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(child: Text(student.name[0])),
                        title: Text(student.name),
                        subtitle: Text(student.className),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => StudentHistoryScreen(
                              store: widget.store,
                              student: student,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// Displays one student's attendance summary and chronological record history.
class StudentHistoryScreen extends StatelessWidget {
  /// Creates a history view for one directory entry.
  const StudentHistoryScreen({
    required this.store,
    required this.student,
    super.key,
  });

  /// Shared store used to listen for changes to this student's history.
  final AttendanceStore store;

  /// Student whose history is displayed.
  final Student student;

  /// Builds a live individual summary and record list.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(student.name)),
      body: ValueListenableBuilder<List<AttendanceRecord>>(
        valueListenable: store.recordsListenable,
        builder: (context, records, _) {
          final history =
              records.where((record) => record.studentId == student.id).toList()
                ..sort((first, second) => second.date.compareTo(first.date));
          final summary = _StudentHistorySummary(history);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SectionHeading(
                        title: student.name,
                        subtitle: student.className,
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: [
                          Chip(label: Text('${summary.total} days recorded')),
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
              ),
              const SizedBox(height: 18),
              const SectionHeading(title: 'Attendance history'),
              const SizedBox(height: 8),
              if (history.isEmpty)
                const Card(
                  child: ListTile(
                    title: Text('There are no attendance records yet.'),
                  ),
                )
              else
                for (final record in history)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Icon(_statusIcon(record.status)),
                      ),
                      title: Text(record.status.label),
                      subtitle: Text(_formatDate(record.date)),
                      trailing: Text(record.className),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }

  /// Chooses a visual icon that matches the saved attendance outcome.
  IconData _statusIcon(AttendanceStatus status) => switch (status) {
    AttendanceStatus.present => Icons.check_circle_outline,
    AttendanceStatus.absent => Icons.cancel_outlined,
    AttendanceStatus.late => Icons.schedule,
  };

  /// Formats record dates consistently across the history list.
  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
}

/// Calculates history counts and attendance percentage directly from source records.
class _StudentHistorySummary {
  /// Creates a derived summary for the supplied student's history.
  const _StudentHistorySummary(this.records);

  /// Student's history records used for every derived value.
  final List<AttendanceRecord> records;

  /// Total number of recorded school days.
  int get total => records.length;

  /// Number of days the student was present.
  int get present => records
      .where((record) => record.status == AttendanceStatus.present)
      .length;

  /// Number of days the student was absent.
  int get absent => records
      .where((record) => record.status == AttendanceStatus.absent)
      .length;

  /// Number of days the student arrived late.
  int get late =>
      records.where((record) => record.status == AttendanceStatus.late).length;

  /// Treats a late arrival as attendance while keeping absence outside the numerator.
  double get percentage => total == 0 ? 0 : (present + late) / total * 100;
}
