import '../../../core/data/child.dart';
import '../../../core/utils/json.dart';

class ClassTiming {
  const ClassTiming({this.day, this.start, this.end});

  final String? day;
  final TimeOfDayValue? start;
  final TimeOfDayValue? end;

  factory ClassTiming.fromJson(J j) => ClassTiming(day: j.str('day'), start: j.time('start'), end: j.time('end'));
}

class Contact {
  const Contact({this.relation, this.name, this.mobile, this.occupation});

  final String? relation;
  final String? name;
  final String? mobile;
  final String? occupation;

  factory Contact.fromJson(J j) => Contact(
        relation: j.str('relation'),
        name: j.str('name'),
        mobile: j.str('mobile'),
        occupation: j.str('occupation'),
      );
}

class ProfileData {
  const ProfileData({
    this.student,
    this.admissionNumber,
    this.admissionDate,
    this.dateOfBirth,
    this.age,
    this.bloodGroup,
    this.academicYear,
    this.school,
    this.group,
    this.address,
    this.area,
    this.skills,
    this.achievements,
    this.standard,
    this.batch,
    this.temporaryBatch = false,
    this.timings = const [],
    this.contacts = const [],
    this.updateNote,
  });

  final Child? student;
  final String? admissionNumber;
  final DateTime? admissionDate;
  final DateTime? dateOfBirth;

  /// The server may send a number or text like "12 years".
  final String? age;
  final String? bloodGroup;
  final String? academicYear;
  final String? school;
  final String? group;
  final String? address;
  final String? area;
  final String? skills;
  final String? achievements;
  final String? standard;
  final String? batch;
  final bool temporaryBatch;
  final List<ClassTiming> timings;
  final List<Contact> contacts;
  final String? updateNote;

  factory ProfileData.fromJson(J j) {
    final d = j.obj('details');
    final c = j.obj('class');
    return ProfileData(
      student: Child.tryParse(j.obj('student')),
      admissionNumber: d.str('admission_number'),
      admissionDate: d.date('admission_date'),
      dateOfBirth: d.date('date_of_birth'),
      age: d.str('age'),
      bloodGroup: d.str('blood_group'),
      academicYear: d.str('academic_year'),
      school: d.str('school'),
      group: d.str('group'),
      address: d.str('address'),
      area: d.str('area'),
      skills: d.str('skills'),
      achievements: d.str('achievements'),
      standard: c.str('standard'),
      batch: c.str('batch'),
      temporaryBatch: c.boolean('temporary_batch'),
      timings: c.listOf('timings', ClassTiming.fromJson),
      contacts: j.listOf('contacts', Contact.fromJson),
      updateNote: j.str('update_note'),
    );
  }
}
