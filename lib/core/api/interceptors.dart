import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../config.dart';
import 'endpoints.dart';

const tokenHeader = 'X-Parent-Token';
const staffTokenHeader = 'X-Staff-Token';

/// Adds the session token to every signed-in call (`X-Parent-Token`, or
/// `X-Staff-Token` for staff), and reports 401 / 403 so the app can sign out
/// or refresh the children list.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.tokenOf,
    required this.onUnauthorized,
    required this.onForbidden,
    this.isStaff,
  });

  final String? Function() tokenOf;

  /// True when the signed-in account is staff.
  final bool Function()? isStaff;
  final void Function(DioException error) onUnauthorized;
  final void Function(DioException error) onForbidden;

  static bool isPublic(RequestOptions options) {
    final path = options.path;
    return Endpoints.public.any((m) => path.endsWith('${AppConfig.methodPrefix}$m'));
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!isPublic(options)) {
      final token = tokenOf();
      if (token != null && token.isNotEmpty) {
        options.headers[(isStaff?.call() ?? false) ? staffTokenHeader : tokenHeader] = token;
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final status = err.response?.statusCode;
    // A 401 on login is a wrong password, not an expired session.
    if (!isPublic(err.requestOptions)) {
      if (status == 401) onUnauthorized(err);
      if (status == 403) onForbidden(err);
    }
    handler.next(err);
  }
}

/// Debug-only request log. Never prints headers or bodies, so the token and
/// passwords cannot end up in logs.
class SafeLogInterceptor extends Interceptor {
  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('[api] ${response.requestOptions.method} ${_short(response.requestOptions)} '
          '-> ${response.statusCode}');
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('[api] ${err.requestOptions.method} ${_short(err.requestOptions)} '
          '-> ${err.response?.statusCode ?? err.type.name}'
          '${err.response == null && err.error != null ? ' (${err.error.runtimeType}: ${err.error})' : ''}');
    }
    handler.next(err);
  }

  String _short(RequestOptions o) => o.uri.path.replaceFirst(AppConfig.methodPrefix, '');
}
