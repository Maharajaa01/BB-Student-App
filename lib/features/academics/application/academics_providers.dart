import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/endpoints.dart';
import '../../../core/data/cached.dart';
import '../../../core/data/endpoint_notifier.dart';
import '../data/academics_models.dart';

final attendanceProvider = AsyncNotifierProvider.family<EndpointNotifier<AttendanceData>,
    Cached<AttendanceData>, StudentMonth>(
  (a) => EndpointNotifier(Endpoints.attendance, AttendanceData.fromJson, student: a.student, month: a.month),
);

final performanceProvider = AsyncNotifierProvider.family<EndpointNotifier<PerformanceData>,
    Cached<PerformanceData>, StudentMonth>(
  (a) => EndpointNotifier(Endpoints.performance, PerformanceData.fromJson, student: a.student, month: a.month),
);

final testsProvider =
    AsyncNotifierProvider.family<EndpointNotifier<TestsData>, Cached<TestsData>, StudentMonth>(
  (a) => EndpointNotifier(Endpoints.tests, TestsData.fromJson, student: a.student, month: a.month),
);

final testDetailProvider = AsyncNotifierProvider.autoDispose
    .family<EndpointNotifier<TestItem>, Cached<TestItem>, ({String student, String testId})>(
  (a) => EndpointNotifier(
    Endpoints.test,
    (j) => TestItem.fromJson(j.obj('test')),
    student: a.student,
    extra: {'test_id': a.testId},
  ),
);

final behaviourProvider =
    AsyncNotifierProvider.family<EndpointNotifier<BehaviourData>, Cached<BehaviourData>, StudentMonth>(
  (a) => EndpointNotifier(Endpoints.behaviour, BehaviourData.fromJson, student: a.student, month: a.month),
);

final homeworkProvider =
    AsyncNotifierProvider.family<EndpointNotifier<HomeworkData>, Cached<HomeworkData>, StudentMonth>(
  (a) => EndpointNotifier(Endpoints.homework, HomeworkData.fromJson, student: a.student, month: a.month),
);

final disciplineProvider =
    AsyncNotifierProvider.family<EndpointNotifier<DisciplineData>, Cached<DisciplineData>, String>(
  (student) => EndpointNotifier(Endpoints.discipline, DisciplineData.fromJson, student: student),
);
