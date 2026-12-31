import 'package:app1_student_pass/domain/student_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StudentProfile.current', () {
    const profile = StudentProfile.current;

    test('holds the details confirmed by Joe', () {
      expect(profile.fullName, 'Joel Olubusoro Igbekele');
      expect(profile.preferredName, 'Joe');
      expect(profile.matricNumber, '24/10mss050');
      expect(profile.department, 'Software Engineering');
      expect(profile.level, '300 Level');
      expect(profile.institution, 'Thomas Adewumi University');
      expect(
        profile.course,
        'TAU-CSC 307 — Mobile App Development with Flutter',
      );
      expect(profile.email, 'joeloluwaseun51@gmail.com');
      expect(profile.phone, '09101512770');
    });

    test('uses a neutral academic bio built only from confirmed details', () {
      expect(
        profile.biography,
        'Software Engineering student at Thomas Adewumi University, '
        'currently taking TAU-CSC 307 — Mobile App Development with Flutter.',
      );
    });

    test('keeps GitHub as the not-provided placeholder', () {
      expect(profile.github, StudentProfile.notProvided);
      expect(profile.hasGithub, isFalse);
    });

    test('marks confirmed fields as present', () {
      expect(profile.hasLevel, isTrue);
      expect(profile.hasEmail, isTrue);
      expect(profile.hasPhone, isTrue);
    });

    test('derives the initials JI from first and last names', () {
      expect(profile.initials, 'JI');
    });

    test('preferred name is Joe and differs from the full name', () {
      expect(profile.preferredName, 'Joe');
      expect(profile.preferredName, isNot(profile.fullName));
    });
  });

  group('StudentProfile helpers', () {
    test('isProvided trims, ignores case and rejects the placeholder', () {
      expect(StudentProfile.isProvided('  hello  '), isTrue);
      expect(StudentProfile.isProvided('Not provided'), isFalse);
      expect(StudentProfile.isProvided('  not PROVIDED '), isFalse);
      expect(StudentProfile.isProvided(''), isFalse);
      expect(StudentProfile.isProvided('   '), isFalse);
    });

    test(
      'displayValue trims supplied values and falls back to the placeholder',
      () {
        expect(
          StudentProfile.displayValue('  joe@example.com '),
          'joe@example.com',
        );
        expect(StudentProfile.displayValue('Not provided'), 'Not provided');
        expect(StudentProfile.displayValue('  '), 'Not provided');
      },
    );

    test('initials handle a single name', () {
      const profile = StudentProfile(
        fullName: 'Joe',
        preferredName: 'Joe',
        matricNumber: '24/10mss050',
        department: 'Software Engineering',
        institution: 'Thomas Adewumi University',
        course: 'TAU-CSC 307',
        biography: 'Bio',
      );
      expect(profile.initials, 'J');
    });

    test('initials ignore extra whitespace and use first and last words', () {
      const profile = StudentProfile(
        fullName: '  joel   olubusoro   igbekele ',
        preferredName: 'Joe',
        matricNumber: '24/10mss050',
        department: 'Software Engineering',
        institution: 'Thomas Adewumi University',
        course: 'TAU-CSC 307',
        biography: 'Bio',
      );
      expect(profile.initials, 'JI');
    });

    test('initials are empty when no name is supplied', () {
      const profile = StudentProfile(
        fullName: '   ',
        preferredName: 'Joe',
        matricNumber: '24/10mss050',
        department: 'Software Engineering',
        institution: 'Thomas Adewumi University',
        course: 'TAU-CSC 307',
        biography: 'Bio',
      );
      expect(profile.initials, isEmpty);
    });

    test('optional fields default to the neutral placeholder', () {
      const profile = StudentProfile(
        fullName: 'Test Student',
        preferredName: 'Test',
        matricNumber: '24/10test001',
        department: 'Software Engineering',
        institution: 'Thomas Adewumi University',
        course: 'TAU-CSC 307',
        biography: 'Bio',
      );
      expect(profile.level, StudentProfile.notProvided);
      expect(profile.email, StudentProfile.notProvided);
      expect(profile.phone, StudentProfile.notProvided);
      expect(profile.github, StudentProfile.notProvided);
      expect(profile.hasLevel, isFalse);
      expect(profile.hasEmail, isFalse);
      expect(profile.hasPhone, isFalse);
      expect(profile.hasGithub, isFalse);
    });
  });
}
