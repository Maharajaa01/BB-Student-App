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
    );
  }

  static List<Child> listFrom(J j, String key) => [
        for (final c in j.list(key))
          ?tryParse(c),
      ];

  String get displayName => name ?? id;
  String get firstName => Fmt.firstName(displayName);

  /// "8th · Evening"
  String get classLine => [standard, batch].whereType<String>().join(' · ');

  @override
  bool operator ==(Object other) => other is Child && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
