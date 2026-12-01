import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'dio_adapter_stub.dart'
    if (dart.library.io) 'dio_adapter_io.dart'
    if (dart.library.js_interop) 'dio_adapter_web.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  ApiException(this.message, {this.statusCode, this.data});

  @override
  String toString() => message;
}

class ApiClient {
  static const String defaultBaseUrl = 'http://localhost:5000';
  static const String defaultTrustedOrigin = 'http://localhost:5173';

  final Dio dio;
  String _baseUrl;
  String _trustedOrigin;
  bool _initialized = false;

  ApiClient({
    String baseUrl = defaultBaseUrl,
    String trustedOrigin = defaultTrustedOrigin,
  })  : _baseUrl = _normalizeUrl(baseUrl),
        _trustedOrigin = _normalizeUrl(trustedOrigin),
        dio = Dio(
          BaseOptions(
            baseUrl: _normalizeUrl(baseUrl),
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 30),
            sendTimeout: const Duration(seconds: 60),
            headers: {
              'Accept': 'application/json',
            },
            validateStatus: (status) => status != null && status >= 200 && status < 300,
          ),
        );

  String get baseUrl => _baseUrl;
  String get trustedOrigin => _trustedOrigin;
  bool get isInitialized => _initialized;

  static String _normalizeUrl(String url) {
    final trimmed = url.trim();
    if (trimmed.endsWith('/')) {
      return trimmed.substring(0, trimmed.length - 1);
    }
    return trimmed;
  }

  Future<void> init({String? baseUrl, String? trustedOrigin}) async {
    if (baseUrl != null && baseUrl.isNotEmpty) {
      _baseUrl = _normalizeUrl(baseUrl);
      dio.options.baseUrl = _baseUrl;
    }
    if (trustedOrigin != null && trustedOrigin.isNotEmpty) {
      _trustedOrigin = _normalizeUrl(trustedOrigin);
    }
    await configureDioPlatform(dio, _trustedOrigin);
    _initialized = true;
  }

  Future<void> updateConfig({
    required String baseUrl,
    required String trustedOrigin,
  }) async {
    _baseUrl = _normalizeUrl(baseUrl);
    _trustedOrigin = _normalizeUrl(trustedOrigin);
    dio.options.baseUrl = _baseUrl;
    if (!kIsWeb) {
      dio.options.headers['Origin'] = _trustedOrigin;
      dio.options.headers['Referer'] = '$_trustedOrigin/';
    }
  }

  String resolveMediaUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return path;
    }
    if (path.startsWith('/')) {
      return '$_baseUrl$path';
    }
    return '$_baseUrl/$path';
  }

  static ApiException parseError(Object error) {
    if (error is ApiException) return error;
    if (error is DioException) {
      final status = error.response?.statusCode;
      final data = error.response?.data;
      if (data is Map<String, dynamic>) {
        final msg = data['message']?.toString() ?? data['error']?.toString();
        if (msg != null && msg.isNotEmpty) {
          return ApiException(msg, statusCode: status, data: data);
        }
      } else if (data is String && data.isNotEmpty) {
        return ApiException(data, statusCode: status, data: data);
      }

      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return ApiException(
            'Request timed out while contacting the Monasebty server.',
            statusCode: status,
          );
        case DioExceptionType.connectionError:
          return ApiException(
            'Could not reach the backend server. Check that the server is running and the URL in Settings is correct.',
            statusCode: status,
          );
        default:
          return ApiException(
            error.message ?? 'Network request failed.',
            statusCode: status,
          );
      }
    }
    return ApiException(error.toString());
  }
}
