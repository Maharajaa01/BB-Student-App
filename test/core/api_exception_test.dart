import 'dart:convert';

import 'package:bb_academy_parent/core/api/api_exception.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Builds Frappe's `_server_messages`: a JSON string of a list of JSON strings.
String serverMessages(List<String> messages) =>
    jsonEncode([for (final m in messages) jsonEncode({'message': m, 'title': 'Message', 'indicator': 'red'})]);

DioException badResponse(int status, Object? data) {
  final request = RequestOptions(path: '/api/method/x');
  return DioException(
    requestOptions: request,
    type: DioExceptionType.badResponse,
    response: Response<Object?>(requestOptions: request, statusCode: status, data: data),
  );
}

void main() {
  group('parseServerMessage', () {
    test('reads the double-encoded _server_messages', () {
      final body = {
        'exc_type': 'ValidationError',
        '_server_messages': serverMessages(['Wrong password...']),
      };
      expect(ApiException.parseServerMessage(body), 'Wrong password...');
    });

    test('joins several messages and strips HTML', () {
      final body = {
        '_server_messages': serverMessages(['<b>First</b> line', 'Second &amp; last<br>line']),
      };
      expect(ApiException.parseServerMessage(body), 'First line\nSecond & last\nline');
    });

    test('accepts the body as a raw JSON string', () {
      final body = jsonEncode({'_server_messages': serverMessages(['From a string'])});
      expect(ApiException.parseServerMessage(body), 'From a string');
    });

    test('accepts the body as bytes (download endpoints)', () {
      final body = utf8.encode(jsonEncode({'_server_messages': serverMessages(['Receipt not found.'])}));
      expect(ApiException.parseServerMessage(body), 'Receipt not found.');
    });

    test('falls back to `exception`, without the class name (real 401 body)', () {
      final body = {
        'exception': 'frappe.exceptions.AuthenticationError: Please sign in again.',
        'exc_type': 'AuthenticationError',
      };
      expect(ApiException.parseServerMessage(body), 'Please sign in again.');
    });

    test('falls back to exc_type when there is no text', () {
      expect(ApiException.parseServerMessage({'exc_type': 'DoesNotExistError'}), 'Does not exist error');
    });

    test('a bare exception class name is not shown as text', () {
      final body = {'exception': 'frappe.exceptions.PermissionError', 'exc_type': 'PermissionError'};
      expect(ApiException.parseServerMessage(body), 'Permission error');
    });

    test('malformed _server_messages falls through to the next field', () {
      final body = {'_server_messages': 'not json', 'exception': 'frappe.exceptions.ValidationError: Fallback'};
      expect(ApiException.parseServerMessage(body), 'Fallback');
    });

    test('an HTML error page yields nothing', () {
      expect(ApiException.parseServerMessage('<html><body>502 Bad Gateway</body></html>'), isNull);
    });

    test('null and empty bodies yield nothing', () {
      expect(ApiException.parseServerMessage(null), isNull);
      expect(ApiException.parseServerMessage(<String, dynamic>{}), isNull);
    });
  });

  group('fromDioError', () {
    test('maps status codes to kinds', () {
      final body = {'_server_messages': serverMessages(['Text'])};
      expect(ApiException.fromDioError(badResponse(401, body)).kind, ApiErrorKind.unauthorized);
      expect(ApiException.fromDioError(badResponse(403, body)).kind, ApiErrorKind.forbidden);
      expect(ApiException.fromDioError(badResponse(404, body)).kind, ApiErrorKind.notFound);
      expect(ApiException.fromDioError(badResponse(417, body)).kind, ApiErrorKind.validation);
      expect(ApiException.fromDioError(badResponse(429, body)).kind, ApiErrorKind.rateLimited);
      expect(ApiException.fromDioError(badResponse(500, body)).kind, ApiErrorKind.server);
    });

    test('keeps the message for 4xx but hides 5xx tracebacks', () {
      final body = {'_server_messages': serverMessages(['Shown to the parent'])};
      expect(ApiException.fromDioError(badResponse(417, body)).message, 'Shown to the parent');
      expect(ApiException.fromDioError(badResponse(500, {'exception': 'Traceback ...'})).message, isNull);
    });

    test('timeouts and connection errors are network errors', () {
      final request = RequestOptions(path: '/x');
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.receiveTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.connectionError,
      ]) {
        final e = ApiException.fromDioError(DioException(requestOptions: request, type: type));
        expect(e.kind, ApiErrorKind.network, reason: '$type');
        expect(e.isTransient, isTrue);
      }
    });

    test('validation errors are not transient (cached data is not kept for them)', () {
      expect(const ApiException(ApiErrorKind.validation).isTransient, isFalse);
      expect(const ApiException(ApiErrorKind.unauthorized).isTransient, isFalse);
    });
  });
}
