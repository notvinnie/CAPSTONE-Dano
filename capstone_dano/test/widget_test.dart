import 'package:flutter_test/flutter_test.dart';

import 'package:capstone_dano/data/student_id.dart';
import 'package:capstone_dano/main.dart';

void main() {
  group('StudentId', () {
    test('normalize removes spaces and adds dashes to 9 digits', () {
      expect(StudentId.normalize(' 21-0001-001 '), '21-0001-001');
      expect(StudentId.normalize('210001001'), '21-0001-001');
    });

    test('isValid accepts normal IDs and rejects bad ones', () {
      expect(StudentId.isValid('21-0001-001'), isTrue);
      expect(StudentId.isValid('210001001'), isTrue);
      expect(StudentId.isValid('2021-0001'), isFalse);
      expect(StudentId.isValid('21-0001-00'), isFalse);
      expect(StudentId.isValid('ab-cdef-ghi'), isFalse);
      expect(StudentId.isValid(''), isFalse);
    });

    test('keyFor is stable for the same student and target', () {
      final a = StudentId.keyFor('21-0001-001', 'Quiz Bee');
      final b = StudentId.keyFor(' 210001001 ', 'Quiz Bee');
      expect(a, b);
      expect(a.length, 64);
    });

    test('keyFor differs per target and per student', () {
      expect(
        StudentId.keyFor('21-0001-001', 'Quiz Bee'),
        isNot(StudentId.keyFor('21-0001-001', 'Career Fair')),
      );
      expect(
        StudentId.keyFor('21-0001-001', 'Quiz Bee'),
        isNot(StudentId.keyFor('21-0001-002', 'Quiz Bee')),
      );
    });

    test('keyFor does not contain the student ID', () {
      expect(StudentId.keyFor('21-0001-001', 'Quiz Bee').contains('210001001'), isFalse);
    });
  });

  testWidgets('home screen shows the title and both buttons', (tester) async {
    await tester.pumpWidget(const FeedbackApp());
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Student Feedback'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
    expect(find.text('View results'), findsOneWidget);
  });
}
