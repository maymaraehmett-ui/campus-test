class StudentProfile {
  const StudentProfile({
    required this.fullName,
    required this.studentId,
    required this.email,
    required this.department,
    required this.academicYear,
  });

  final String fullName;
  final String studentId;
  final String email;
  final String department;
  final String academicYear;

  factory StudentProfile.fromMap(Map<String, dynamic> data) {
    return StudentProfile(
      fullName: data['fullName'] as String? ?? '',
      studentId: data['studentId'] as String? ?? '',
      email: data['email'] as String? ?? '',
      department: data['department'] as String? ?? '',
      academicYear: data['academicYear'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
    'fullName': fullName.trim(),
    'studentId': studentId.trim(),
    'email': email.trim(),
    'department': department,
    'academicYear': academicYear,
  };
}
