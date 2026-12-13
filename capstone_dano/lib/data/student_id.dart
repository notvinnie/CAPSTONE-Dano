import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Handles the student ID without ever storing it.
///
/// The ID is combined with the teacher/event name and turned into a one-way
/// SHA-256 hash. That hash is used as the Firestore document ID of the
/// rating, so the database itself refuses a second rating from the same
/// student for the same target. The ID is never saved, and the rating
/// document holds no field that points back to the student.
class StudentId {
  /// Student ID format: 00-0000-000 (2 digits, 4 digits, 3 digits).
  static final RegExp _format = RegExp(r'^\d{2}-\d{4}-\d{3}$');

  /// Mixed into every hash so the IDs cannot be looked up in a ready-made
  /// table of hashes. Do not change it after students start rating, or
  /// earlier ratings will no longer match and duplicates would slip through.
  static const String _pepper = 'capstone-dano-evaluation-v1';

  /// Removes spaces and adds the dashes when only 9 digits were typed, so
  /// "21-0001-001 " and "210001001" count as the same student.
  static String normalize(String input) {
    final value = input.replaceAll(RegExp(r'\s+'), '');
    if (RegExp(r'^\d{9}$').hasMatch(value)) {
      return '${value.substring(0, 2)}-${value.substring(2, 6)}-${value.substring(6)}';
    }
    return value;
  }

  static bool isValid(String input) => _format.hasMatch(normalize(input));

  /// The document ID for this student rating this target.
  static String keyFor(String studentId, String target) {
    final raw = '$_pepper|${normalize(studentId)}|$target';
    return sha256.convert(utf8.encode(raw)).toString();
  }
}
