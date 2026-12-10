import 'package:dio/dio.dart' show DioMediaType, MultipartFile;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/api/endpoints.dart';
import '../../../core/data/providers.dart';
import '../../../core/utils/json.dart';

final reachedHomeRepositoryProvider = Provider<ReachedHomeRepository>(
  (ref) => ReachedHomeRepository(ref.watch(apiClientProvider)),
);

class ReachedHomeRepository {
  ReachedHomeRepository(
    this._api, {
    this.retryDelays = const [Duration(seconds: 1), Duration(seconds: 2), Duration(seconds: 4)],
  });

  final ApiClient _api;

  /// Waits between automatic retries on a network failure (3 retries).
  final List<Duration> retryDelays;

  /// Confirms "reached home". The server is idempotent, so a retry after a
  /// lost response is safe. Returns the new `reached_home` object.
  Future<JsonMap> confirm({required String student, double? latitude, double? longitude}) => _withRetries(
    () => _api.post(
      Endpoints.reachedHomeConfirm,
      body: {'student': student, 'latitude': latitude, 'longitude': longitude},
    ),
  );

  /// Confirms "reached home" with a recorded voice note, for when the phone
  /// can't show the child is home (at a relative's house, phone elsewhere).
  /// The server counts it as reached home in every location mode.
  Future<JsonMap> confirmWithVoice({
    required String student,
    required String audioPath,
    required Duration duration,
    double? latitude,
    double? longitude,
  }) => _withRetries(
    () async => _api.postMultipart(
      Endpoints.reachedHomeConfirmWithVoice,
      fields: {
        'student': student,
        'duration': duration.inSeconds,
        'latitude': latitude,
        'longitude': longitude,
      },
      // A fresh MultipartFile each attempt: one can only be sent once.
      files: {
        'voice_note': await MultipartFile.fromFile(
          audioPath,
          filename: 'voice_note.m4a',
          contentType: DioMediaType('audio', 'mp4'),
        ),
      },
    ),
  );

  Future<JsonMap> _withRetries(Future<JsonMap> Function() send) async {
    var attempt = 0;
    while (true) {
      try {
        final json = await send();
        return J.of(json).obj('reached_home').raw;
      } on ApiException catch (e) {
        final retryable = e.kind == ApiErrorKind.network || e.kind == ApiErrorKind.server;
        if (!retryable || attempt >= retryDelays.length) rethrow;
        await Future<void>.delayed(retryDelays[attempt]);
        attempt++;
      }
    }
  }
}
