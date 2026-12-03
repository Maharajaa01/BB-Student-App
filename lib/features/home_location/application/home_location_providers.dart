import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/endpoints.dart';
import '../../../core/data/cached.dart';
import '../../../core/data/endpoint_notifier.dart';
import '../../../core/data/providers.dart';
import '../../../core/utils/json.dart';
import '../data/home_location_models.dart';

final homeLocationProvider = AsyncNotifierProvider.autoDispose
    .family<EndpointNotifier<HomeLocationData>, Cached<HomeLocationData>, String>(
  (student) => EndpointNotifier(Endpoints.homeLocation, HomeLocationData.fromJson, student: student),
);

final homeLocationRepositoryProvider = Provider<HomeLocationRepository>(HomeLocationRepository.new);

class HomeLocationRepository {
  HomeLocationRepository(this._ref);

  final Ref _ref;

  /// The latitude / longitude saved on the Student, always fresh from the server.
  Future<HomeLocationData> fetch(String student) async => HomeLocationData.fromJson(
        J.of(await _ref.read(apiClientProvider).get(Endpoints.homeLocation, query: {'student': student})),
      );

  /// Returns the ids updated (this child plus any siblings).
  Future<List<String>> save({
    required String student,
    required double latitude,
    required double longitude,
    double? accuracy,
    List<String> alsoFor = const [],
  }) async {
    final json = await _ref.read(apiClientProvider).post(Endpoints.setHomeLocation, body: {
      'student': student,
      'latitude': latitude,
      'longitude': longitude,
      'accuracy': accuracy?.round(),
      if (alsoFor.isNotEmpty) 'also_for': jsonEncode(alsoFor),
    });
    return J.of(json).strings('updated');
  }
}
