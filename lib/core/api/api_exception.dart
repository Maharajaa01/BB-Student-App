import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

enum ApiErrorKind {
  /// 401: signed out, token expired, account disabled (or a wrong password on login).
  unauthorized,

  /// 403: the student is not linked to this number, or a receipt is not available.
  forbidden,

  /// 404: e.g. no photo.
  notFound,

  /// 417 (or another 4xx with a message): meant to be shown to the user as is.
  validation,

  /// 429: too many attempts.
  rateLimited,

  /// 5xx.
  server,

  /// No connection, DNS failure, timeout.
  network,

  cancelled,
  unknown,
}

/// The one error type the rest of the app sees.
class ApiException implements Exception {
  const ApiException(this.kind, {this.message, this.statusCode});

  final ApiErrorKind kind;

  /// The server's user-facing text, if it sent one (HTML stripped).
  final String? message;
  final int? statusCode;

  /// Whether the app may keep showing cached data for this failure.
  bool get isTransient =>
      kind == ApiErrorKind.network || kind == ApiErrorKind.server || kind == ApiErrorKind.unknown;

  bool get isNetwork => kind == ApiErrorKind.network;

  factory ApiException.fromDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
      case DioExceptionType.transformTimeout:
        return const ApiException(ApiErrorKind.network);
      case DioExceptionType.cancel:
        return const ApiException(ApiErrorKind.cancelled);
      case DioExceptionType.badCertificate:
        return const ApiException(ApiErrorKind.network);
      case DioExceptionType.badResponse:
      case DioExceptionType.unknown:
        break;
    }
    if (e.error is SocketException || e.error is HandshakeException) {
      return const ApiException(ApiErrorKind.network);
    }
    final response = e.response;
    // No response and no socket error: a bug or bad data, not a lost connection.
    if (response == null) return const ApiException(ApiErrorKind.unknown);
    return ApiException.fromResponse(response.statusCode, response.data);
  }

  factory ApiException.fromResponse(int? status, Object? data) {
    final message = parseServerMessage(data);
    final kind = switch (status) {
      401 => ApiErrorKind.unauthorized,
      403 => ApiErrorKind.forbidden,
      404 => ApiErrorKind.notFound,
      417 => ApiErrorKind.validation,
      429 => ApiErrorKind.rateLimited,
      final s? when s >= 500 => ApiErrorKind.server,
      final s? when s >= 400 => message != null ? ApiErrorKind.validation : ApiErrorKind.unknown,
      _ => ApiErrorKind.unknown,
    };
    // A 5xx traceback is not for parents.
    return ApiException(kind, message: kind == ApiErrorKind.server ? null : message, statusCode: status);
  }

  /// Pulls the user-facing text out of a Frappe error body.
  ///
  /// Order: `_server_messages` (a JSON string holding a list of JSON strings,
  /// each with a `message`), then `exception` ("frappe.exceptions.X: text"),
  /// then `message` if it is a string, then `exc_type`.
  static String? parseServerMessage(Object? data) {
    Object? body = data;
    if (body is List<int>) {
      try {
        body = utf8.decode(body);
      } catch (_) {
        return null;
      }
    }
    if (body is String) {
      try {
        body = jsonDecode(body);
      } catch (_) {
        return null; // An HTML error page: nothing usable.
      }
    }
    if (body is! Map) return null;

    final serverMessages = body['_server_messages'];
    if (serverMessages != null) {
      final texts = <String>[];
      try {
        final outer = serverMessages is String ? jsonDecode(serverMessages) : serverMessages;
        if (outer is List) {
          for (final item in outer) {
            Object? inner = item;
            if (inner is String) {
              try {
                inner = jsonDecode(inner);
              } catch (_) {
                // A plain string message.
              }
            }
            final text = inner is Map ? inner['message'] : inner;
            if (text is String) {
              final clean = stripHtml(text);
              if (clean.isNotEmpty) texts.add(clean);
            }
          }
        }
      } catch (_) {
        // Fall through to the other fields.
      }
      if (texts.isNotEmpty) return texts.join('\n');
    }

    final exception = body['exception'];
    if (exception is String && exception.trim().isNotEmpty) {
      // "frappe.exceptions.AuthenticationError: Please sign in again."
      final m = RegExp(r'^[\w.]+(?:Error|Exception|Exceeded\w*)\s*:\s*(.+)$', dotAll: true)
          .firstMatch(exception.trim());
      if (m != null) {
        final text = stripHtml(m.group(1)!);
        if (text.isNotEmpty) return text;
      } else if (!RegExp(r'^[\w.]+$').hasMatch(exception.trim())) {
        // Free text without a class prefix; a bare class name is not shown.
        return stripHtml(exception);
      }
    }

    final message = body['message'];
    if (message is String && message.trim().isNotEmpty) return stripHtml(message);

    final excType = body['exc_type'];
    if (excType is String && excType.trim().isNotEmpty) return _humanise(excType);
    return null;
  }

  static String stripHtml(String s) => s
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .trim();

  /// "ValidationError" -> "Validation error".
  static String _humanise(String excType) {
    final words = excType
        .replaceAll(RegExp(r'^.*\.'), '')
        .replaceAllMapped(RegExp(r'(?<=[a-z])([A-Z])'), (m) => ' ${m.group(1)!.toLowerCase()}');
    return words;
  }

  @override
  String toString() => 'ApiException($kind, $statusCode, $message)';
}
