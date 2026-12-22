// Business logic layer: immutable student data shared by every attendance feature.
/// A student enrolled in a class at the demonstration school.
class Student {
  /// Creates a student with a stable identifier and class assignment.
  const Student({
    required this.id,
    required this.name,
    required this.className,
  });

  /// Stable key used to connect attendance records to this student.
  final String id;

  /// The student's full name.
  final String name;

  /// The class this student belongs to.
  final String className;

  /// Creates a copy while retaining values that were not changed.
  Student copyWith({String? id, String? name, String? className}) {
    return Student(
      id: id ?? this.id,
      name: name ?? this.name,
      className: className ?? this.className,
    );
  }
}
