// Presentation layer: lets teachers choose a class/date, mark students, and save attendance.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../../data/attendance_store.dart';
import '../../models/attendance_status.dart';
import '../../models/student.dart';
import '../../widgets/attendance_status_selector.dart';
import '../../widgets/section_heading.dart';

/// Teacher page for marking one class roster on a selected date.
class TeacherAttendanceScreen extends StatefulWidget {
  /// Receives the shared store so saved marks update every role's screens.
  const TeacherAttendanceScreen({required this.store, super.key});

  /// Shared application data store.
  final AttendanceStore store;

  @override
  State<TeacherAttendanceScreen> createState() =>
      _TeacherAttendanceScreenState();
}

/// Owns the current class, date, and unsaved status selections.
class _TeacherAttendanceScreenState extends State<TeacherAttendanceScreen> {
  /// Class currently displayed in the attendance roster.
  late String _selectedClass;

  /// Date for which the teacher is entering attendance.
  DateTime _selectedDate = DateTime.now();

  /// Unsaved statuses keyed by student identifier.
  final Map<String, AttendanceStatus> _marks = <String, AttendanceStatus>{};

  /// Initializes the first class and loads today's previously saved marks.
  @override
  void initState() {
    super.initState();
    _selectedClass = widget.store.classNames.first;
    _loadSavedMarks();
  }

  /// Builds selectors, class totals, a scrollable roster, and its save action.
  @override
  Widget build(BuildContext context) {
    final students = _studentsInClass;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
            children: [
              const SectionHeading(
                title: 'Take attendance',
                subtitle: 'Choose a class and mark each student for the selected date.',
              ),
              const SizedBox(height: 16),
              _buildSelectors(context),
              const SizedBox(height: 14),
              _buildClassSummary(students.length),
              const SizedBox(height: 18),
              for (final student in students) _buildStudentCard(student),
              if (students.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No students are enrolled in this class.'),
                ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: students.isEmpty ? null : _confirmSave,
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save attendance'),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Builds the class dropdown and asynchronous calendar picker.
  Widget _buildSelectors(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        DropdownMenu<String>(
          initialSelection: _selectedClass,
          label: const Text('Class'),
          leadingIcon: const Icon(Icons.class_outlined),
          dropdownMenuEntries: widget.store.classNames
              .map(
                (className) => DropdownMenuEntry<String>(
                  value: className,
                  label: className,
                ),
              )
              .toList(),
          onSelected: (className) {
            if (className == null) return;
            setState(() {
              _selectedClass = className;
              _loadSavedMarks();
            });
          },
        ),
        OutlinedButton.icon(
          onPressed: _pickDate,
          icon: const Icon(Icons.calendar_today_outlined),
          label: Text(_formatDate(_selectedDate)),
        ),
      ],
    );
  }

  /// Shows the number of students and marks currently selected for this class.
  Widget _buildClassSummary(int studentCount) {
    final markedCount = _studentsInClass
        .where((student) => _marks.containsKey(student.id))
        .length;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const CircleAvatar(child: Icon(Icons.groups_outlined)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '$_selectedClass · $studentCount students',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Chip(label: Text('$markedCount marked')),
          ],
        ),
      ),
    );
  }

  /// Builds one roster card and lifts the student's changed status into this state.
  Widget _buildStudentCard(Student student) {
    final selectedStatus =
        _marks[student.id] ??
        widget.store
            .recordFor(
              studentId: student.id,
              className: _selectedClass,
              date: _selectedDate,
            )
            ?.status ??
        AttendanceStatus.present;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(child: Text(_initials(student.name))),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    student.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            AttendanceStatusSelector(
              value: selectedStatus,
              onChanged: (status) {
                setState(() => _marks[student.id] = status);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Opens a date picker, then checks mounted because the picker completes asynchronously.
  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (!mounted || pickedDate == null) return;
    setState(() {
      _selectedDate = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
      );
      _loadSavedMarks();
    });
  }

  /// Confirms before writing marks so a teacher can review the selected class and date.
  Future<void> _confirmSave() async {
    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save attendance?'),
        content: Text(
          'Save marks for $_selectedClass on ${_formatDate(_selectedDate)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (!mounted || shouldSave != true) return;

    widget.store.saveAttendance(
      className: _selectedClass,
      date: _selectedDate,
      marks: Map<String, AttendanceStatus>.of(_marks),
    );
    setState(_loadSavedMarks);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Attendance saved for $_selectedClass.')),
    );
  }

  /// Loads existing marks for the current class/date without creating duplicate state.
  void _loadSavedMarks() {
    _marks.clear();
    for (final student in _studentsInClass) {
      final record = widget.store.recordFor(
        studentId: student.id,
        className: _selectedClass,
        date: _selectedDate,
      );
      if (record != null) _marks[student.id] = record.status;
    }
  }

  /// Provides the roster filtered from the shared student directory.
  List<Student> get _studentsInClass => widget.store.students
      .where((student) => student.className == _selectedClass)
      .toList();

  /// Formats dates with the device's locale-independent short numeric style.
  String _formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  /// Produces initials to make student rows easier to scan.
  String _initials(String name) => name
      .split(' ')
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part[0])
      .join()
      .toUpperCase();
}
