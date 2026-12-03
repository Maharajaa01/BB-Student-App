import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// A canned response.
class FakeResponse {
  const FakeResponse.json(this.body, {this.status = 200}) : bytes = null;
  const FakeResponse.bytes(this.bytes, {this.status = 200}) : body = null;

  final Object? body;
  final List<int>? bytes;
  final int status;
}

/// Answers Dio requests by method name ("home.get_dashboard") without a network.
class FakeApi implements HttpClientAdapter {
  FakeApi(this.routes);

  /// method name -> handler (gets the request so tests can inspect params / body).
  final Map<String, FakeResponse Function(RequestOptions request)> routes;

  final List<RequestOptions> requests = [];

  static const _prefix = '/api/method/bb_tution_management.mobile_api.';

  List<RequestOptions> callsTo(String method) =>
      requests.where((r) => r.uri.path.endsWith('$_prefix$method')).toList();

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    final path = options.uri.path;
    final method = path.contains(_prefix) ? path.substring(path.indexOf(_prefix) + _prefix.length) : path;
    final handler = routes[method];
    final response = handler == null
        ? const FakeResponse.json({'exc_type': 'DoesNotExistError'}, status: 404)
        : handler(options);
    if (response.bytes != null) {
      return ResponseBody.fromBytes(response.bytes!, response.status, headers: {
        Headers.contentTypeHeader: ['application/pdf'],
      });
    }
    final payload = response.status < 300 ? {'message': response.body} : response.body;
    return ResponseBody.fromString(jsonEncode(payload), response.status, headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    });
  }

  @override
  void close({bool force = false}) {}
}
