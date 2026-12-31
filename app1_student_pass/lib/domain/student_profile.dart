/// Immutable description of the student whose digital pass is displayed.
///
/// Every student-specific value lives in [StudentProfile.current], so screens
/// and widgets never duplicate personal information. Values that have not been
/// supplied are stored as [notProvided] and rendered as neutral placeholders
/// instead of invented details.
class StudentProfile {
  const StudentProfile({
    required this.fullName,
    required this.preferredName,
    required this.matricNumber,
    required this.department,
    required this.institution,
    required this.course,
    required this.biography,
    this.level = notProvided,
    this.email = notProvided,
    this.phone = notProvided,
    this.github = notProvided,
  });

  /// Neutral placeholder shown until a value has been supplied.
  static const String notProvided = 'Not provided';

  /// Details confirmed by the student for this assignment.
  ///
  /// * Full name, matriculation number, department, level, email and phone were
  ///   supplied and confirmed by Joe.
  /// * GitHub was not supplied, so it is kept as [notProvided].
  /// * The biography uses only confirmed academic details.
  static const StudentProfile current = StudentProfile(
    fullName: 'Joel Olubusoro Igbekele',
    preferredName: 'Joe',
    matricNumber: '24/10mss050',
    department: 'Software Engineering',
    institution: 'Thomas Adewumi University',
    course: 'TAU-CSC 307 — Mobile App Development with Flutter',
    level: '300 Level',
    email: 'joeloluwaseun51@gmail.com',
    phone: '09101512770',
    github: notProvided,
    biography:
        'Software Engineering student at Thomas Adewumi University, '
        'currently taking TAU-CSC 307 — Mobile App Development with Flutter.',
  );

  /// Full name exactly as confirmed by the student.
  final String fullName;

  /// Short name used in friendly headings such as "About Joe".
  final String preferredName;

  /// Matriculation number assigned by the university.
  final String matricNumber;

  /// Academic department the student belongs to.
  final String department;

  /// University the student is enrolled in.
  final String institution;

  /// Course or programme the student is currently taking.
  final String course;

  /// Short biography shown in the About panel.
  final String biography;

  /// Academic level, e.g. "300 Level". Hidden when not confirmed.
  final String level;

  /// Contact email address.
  final String email;

  /// Contact phone number.
  final String phone;

  /// GitHub username or profile handle.
  final String github;

  /// Whether [level] holds a confirmed value.
  bool get hasLevel => isProvided(level);

  /// Whether [email] holds a confirmed value.
  bool get hasEmail => isProvided(email);

  /// Whether [phone] holds a confirmed value.
  bool get hasPhone => isProvided(phone);

  /// Whether [github] holds a confirmed value.
  bool get hasGithub => isProvided(github);

  /// Returns `true` when [value] is neither blank nor the [notProvided]
  /// placeholder (compared case-insensitively after trimming).
  static bool isProvided(String value) {
    final trimmed = value.trim();
    return trimmed.isNotEmpty &&
        trimmed.toLowerCase() != notProvided.toLowerCase();
  }

  /// The value to show for a contact field: the trimmed value when supplied,
  /// otherwise [notProvided].
  static String displayValue(String value) =>
      isProvided(value) ? value.trim() : notProvided;

  /// Initials derived from the first and last words of [fullName], e.g. "JI"
  /// for "Joel Olubusoro Igbekele". Used for the initials avatar because no
  /// photograph was supplied.
  String get initials {
    final words = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList();
    if (words.isEmpty) {
      return '';
    }
    final first = words.first[0];
    final last = words.length > 1 ? words.last[0] : '';
    return '$first$last'.toUpperCase();
  }
}
