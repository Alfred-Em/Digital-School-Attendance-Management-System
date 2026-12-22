// Business logic layer: defines the roles used to select the demo experience.
/// The two demo roles available from the login screen.
enum UserRole {
  /// Teachers can record class attendance.
  teacher,

  /// Administrators can monitor records and summaries.
  admin;

  /// Human-readable text used by role chips and selection controls.
  String get label => this == UserRole.teacher ? 'Teacher' : 'Admin';
}
