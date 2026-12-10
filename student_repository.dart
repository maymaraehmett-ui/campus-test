import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/student_profile.dart';

class StudentRepository {
  StudentRepository({FirebaseAuth? auth, FirebaseFirestore? firestore})
    : _auth = auth ?? FirebaseAuth.instance,
      _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _students =>
      _firestore.collection('students');

  Stream<StudentProfile?> watchStudent(String uid) {
    return _students.doc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists) return null;
      final data = snapshot.data();
      if (data == null) return null;
      return StudentProfile.fromMap(data);
    });
  }

  Future<void> registerStudent({
    required String fullName,
    required String studentId,
    required String email,
    required String password,
    required String department,
    required String academicYear,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = credential.user;
    if (user == null) {
      throw StateError('Firebase did not return the newly created user.');
    }

    final profile = StudentProfile(
      fullName: fullName.trim(),
      studentId: studentId.trim(),
      email: user.email ?? email.trim(),
      department: department,
      academicYear: academicYear,
    );

    try {
      await _students.doc(user.uid).set(profile.toMap());
    } on FirebaseException catch (error) {
      try {
        await user.delete();
      } on FirebaseException catch (cleanupError) {
        throw FirebaseException(
          plugin: 'campus',
          code: 'registration-incomplete',
          message:
              'The student profile could not be saved '
              '(${error.message ?? error.code}), and the new account could not '
              'be removed (${cleanupError.message ?? cleanupError.code}).',
        );
      }
      rethrow;
    }

    await user.updateDisplayName(profile.fullName);
  }

  Future<void> updateStudent({
    required String uid,
    required StudentProfile profile,
  }) async {
    await _students.doc(uid).set(profile.toMap(), SetOptions(merge: true));
    await _auth.currentUser?.updateDisplayName(profile.fullName);
  }
}
