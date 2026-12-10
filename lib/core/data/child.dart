import '../utils/formatters.dart';
import '../utils/json.dart';

/// The compact student object every screen uses (`child_card`).
class Child {
  const Child({
    required this.id,
    this.name,
    this.standard,
    this.batch,
    this.gender,
    this.status,
    this.relation,
    this.photo,
    this.reachedHomeState,
    this.homeSet,
    this.reachedHomeEnabled = true,
    this.dateOfBirth,
  });

  final String id;
  final String? name;
  final String? standard;
  final String? batch;
  final String? gender;
  final String? status;
  final String? relation;

  /// Server-relative URL of the protected photo, or null.
  final String? photo;

  /// From home.get_children: today's Reached Home state string.
  final String? reachedHomeState;

  /// From home_location siblings: whether a home pin is already set.
  final bool? homeSet;

  /// Student master "Enable Reached Home (Mobile App)". Missing (older
  /// server) means on.
  final bool reachedHomeEnabled;

  /// Date of birth (date only), or null when the office has not entered it
  /// or the server is older.
  final DateTime? dateOfBirth;

  /// Whether [today] (a date) is this child's birthday. A 29 February
  /// birthday is kept on 28 February in other years.
  bool isBirthdayOn(DateTime today) {
    final dob = dateOfBirth;
    if (dob == null) return false;
    final leap = DateTime(today.year, 2, 29).month == 2;
    final day = (dob.month == 2 && dob.day == 29 && !leap) ? 28 : dob.day;
    return today.month == dob.month && today.day == day;
  }

  static Child? tryParse(J j) {
    final id = j.str('student');
    if (id == null) return null;
    return Child(
      id: id,
      name: j.str('student_name'),
      standard: j.str('standard'),
      batch: j.str('batch'),
      gender: j.str('gender'),
      status: j.str('status'),
      relation: j.str('relation'),
      photo: j.str('photo'),
      reachedHomeState: j.str('reached_home'),
      homeSet: j.has('home_set') ? j.boolean('home_set') : null,
      reachedHomeEnabled: j.boolean('reached_home_enabled', fallback: true),
      dateOfBirth: j.date('date_of_birth'),
    );
  }

  static List<Child> listFrom(J j, String key) => [
        for (final c in j.list(key))
          ?tryParse(c),
      ];

  String get displayName => name ?? id;
  String get firstName => Fmt.firstName(displayName);

  /// "8th, Evening"
  String get classLine => [standard, batch].whereType<String>().join(', ');

  @override
  bool operator ==(Object other) => other is Child && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
