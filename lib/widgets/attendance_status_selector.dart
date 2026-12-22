// Presentation layer: reusable status controls for teacher entry and directory details.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../models/attendance_status.dart';

/// Lets a teacher choose exactly one attendance outcome for a student.
class AttendanceStatusSelector extends StatelessWidget {
  /// Creates the Material 3 segmented attendance control.
  const AttendanceStatusSelector({
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// Current status selected for the student.
  final AttendanceStatus value;

  /// Callback used to lift a changed mark to the parent screen.
  final ValueChanged<AttendanceStatus> onChanged;

  /// Builds a touch-friendly selector with all three required outcomes.
  @override
  Widget build(BuildContext context) {
    return SegmentedButton<AttendanceStatus>(
      showSelectedIcon: false,
      segments: AttendanceStatus.values
          .map(
            (status) => ButtonSegment<AttendanceStatus>(
              value: status,
              label: Text(status.label),
            ),
          )
          .toList(),
      selected: <AttendanceStatus>{value},
      onSelectionChanged: (selection) => onChanged(selection.first),
    );
  }
}
