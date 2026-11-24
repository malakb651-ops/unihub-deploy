class StudentSession {
  StudentSession({
    required String studentId,
    required String displayName,
    DateTime? startedAt,
  }) : studentId = studentId.trim(),
       displayName = displayName.trim(),
       startedAt = startedAt ?? DateTime.now() {
    if (this.studentId.isEmpty) {
      throw ArgumentError.value(
        studentId,
        'studentId',
        'Student ID cannot be empty',
      );
    }

    if (this.displayName.isEmpty) {
      throw ArgumentError.value(
        displayName,
        'displayName',
        'Display name cannot be empty',
      );
    }
  }

  final String studentId;
  final String displayName;
  final DateTime startedAt;
}
