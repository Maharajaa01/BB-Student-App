import '../storage/cache_store.dart';
import '../utils/json.dart';
import 'cached.dart';
import 'providers.dart';

/// A cached GET for one student (and optionally one month).
class EndpointNotifier<T> extends CachedNotifier<T> {
  EndpointNotifier(
    this.endpoint,
    this.parser, {
    required this.student,
    this.month,
    this.extra = const {},
  });

  final String endpoint;
  final T Function(J) parser;
  final String student;
  final String? month;
  final Map<String, String> extra;

  @override
  String get cacheKey => CacheStore.key(
        endpoint,
        student,
        [month, ...extra.entries.map((e) => '${e.key}=${e.value}')].whereType<String>().join('&'),
      );

  @override
  Future<JsonMap> fetch() => ref.read(apiClientProvider).get(endpoint, query: {
        'student': student,
        'month': month,
        ...extra,
      });

  @override
  T parse(J json) => parser(json);
}
