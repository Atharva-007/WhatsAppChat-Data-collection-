import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/app_config.dart';
import '../constants/app_constants.dart';
import '../errors/app_exception.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(ref.watch(appConfigProvider));
});

class ApiClient {
  ApiClient(this.config)
    : dio = Dio(
        BaseOptions(
          connectTimeout: AppConstants.defaultTimeout,
          receiveTimeout: AppConstants.defaultTimeout,
          sendTimeout: AppConstants.defaultTimeout,
          responseType: ResponseType.json,
          headers: {'Accept': 'application/json'},
        ),
      ) {
    dio.interceptors.add(AuthTokenInterceptor());
    dio.interceptors.add(RetryInterceptor(dio));
    dio.interceptors.add(ErrorMappingInterceptor());
    if (kDebugMode) {
      dio.interceptors.add(
        LogInterceptor(
          requestBody: true,
          responseBody: true,
          requestHeader: false,
          responseHeader: false,
        ),
      );
    }
  }

  final AppConfig config;
  final Dio dio;
}

class AuthTokenInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = Supabase.instance.client.auth.currentSession?.accessToken;
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}

class RetryInterceptor extends Interceptor {
  RetryInterceptor(this._dio);

  final Dio _dio;

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final retries = (err.requestOptions.extra['retries'] as int?) ?? 0;
    final shouldRetry =
        retries < AppConstants.retryCount &&
        (err.type == DioExceptionType.connectionTimeout ||
            err.type == DioExceptionType.receiveTimeout ||
            err.type == DioExceptionType.connectionError ||
            err.response?.statusCode == 502 ||
            err.response?.statusCode == 503 ||
            err.response?.statusCode == 504);

    if (!shouldRetry) {
      handler.next(err);
      return;
    }

    await Future<void>.delayed(Duration(milliseconds: 400 * (retries + 1)));
    final requestOptions = err.requestOptions;
    requestOptions.extra['retries'] = retries + 1;
    try {
      final response = await _dio.fetch<dynamic>(requestOptions);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }
}

class ErrorMappingInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final message = switch (err.type) {
      DioExceptionType.connectionTimeout => 'Connection timed out',
      DioExceptionType.sendTimeout => 'Request timed out',
      DioExceptionType.receiveTimeout => 'Server response timed out',
      DioExceptionType.connectionError => 'No internet connection',
      DioExceptionType.badResponse =>
        'Server error ${err.response?.statusCode ?? ''}'.trim(),
      _ => err.message ?? 'Network request failed',
    };
    handler.reject(
      DioException(
        requestOptions: err.requestOptions,
        response: err.response,
        type: err.type,
        error: NetworkFailureException(message, cause: err),
      ),
    );
  }
}
