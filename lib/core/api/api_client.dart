import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../config.dart';
import '../utils/json.dart';
import 'api_exception.dart';

/// Thin wrapper over Dio for the parent API: builds method URLs, unwraps
/// Frappe's `{"message": ...}` envelope and turns every failure into an
/// [ApiException].
class ApiClient {
  ApiClient(this.dio);

  final Dio dio;

  static BaseOptions baseOptions() => BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 20),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Accept': 'application/json'},
      );

  static String methodPath(String method) => '${AppConfig.methodPrefix}$method';

  /// Absolute URL for a relative path the server sent (photo, receipt).
  static String absolute(String relative) {
    if (relative.startsWith('http://') || relative.startsWith('https://')) return relative;
    final base = AppConfig.apiBaseUrl.endsWith('/')
        ? AppConfig.apiBaseUrl.substring(0, AppConfig.apiBaseUrl.length - 1)
        : AppConfig.apiBaseUrl;
    return '$base${relative.startsWith('/') ? '' : '/'}$relative';
  }

  Future<JsonMap> get(String method, {Map<String, dynamic>? query, CancelToken? cancel}) =>
      _run(() => dio.get<dynamic>(
            methodPath(method),
            queryParameters: _clean(query),
            cancelToken: cancel,
          ));

  Future<JsonMap> post(String method, {Map<String, dynamic>? body}) => _run(() => dio.post<dynamic>(
        methodPath(method),
        data: _clean(body) ?? const <String, dynamic>{},
        options: Options(contentType: Headers.jsonContentType),
      ));

  /// multipart/form-data POST: [fields] as form fields, [files] as
  /// field name -> file on disk. Frappe reads the fields into form_dict and
  /// the files from request.files.
  Future<JsonMap> postMultipart(
    String method, {
    Map<String, dynamic>? fields,
    required Map<String, MultipartFile> files,
  }) =>
      _run(() => dio.post<dynamic>(
            methodPath(method),
            data: FormData.fromMap({
              for (final e in (_clean(fields) ?? const <String, dynamic>{}).entries) e.key: '${e.value}',
              ...files,
            }),
          ));

  /// Raw bytes from a server-relative URL (receipt PDF).
  Future<Uint8List> getBytes(
    String relativeUrl, {
    void Function(int received, int total)? onProgress,
    CancelToken? cancel,
  }) async {
    try {
      final response = await dio.get<List<int>>(
        absolute(relativeUrl),
        options: Options(responseType: ResponseType.bytes),
        onReceiveProgress: onProgress,
        cancelToken: cancel,
      );
      final data = response.data;
      if (data == null) throw const ApiException(ApiErrorKind.unknown);
      return data is Uint8List ? data : Uint8List.fromList(data);
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<JsonMap> _run(Future<Response<dynamic>> Function() call) async {
    try {
      final response = await call();
      final data = response.data;
      if (data is Map) {
        final message = data['message'];
        if (message is Map) return Map<String, dynamic>.from(message);
        // Some endpoints could return a bare value; keep it addressable.
        return {'value': message};
      }
      return const {};
    } on DioException catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  static Map<String, dynamic>? _clean(Map<String, dynamic>? m) {
    if (m == null) return null;
    return {
      for (final e in m.entries)
        if (e.value != null) e.key: e.value,
    };
  }
}
