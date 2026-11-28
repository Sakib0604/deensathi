import 'package:deensathi/core/error/app_failure.dart';
import 'package:deensathi/core/error/result.dart';
import 'package:dio/dio.dart';

/// Turns the raw JSON body into a typed object, e.g. `GroupDto.fromJson`.
typedef Decoder<T> = T Function(Object? json);

/// Supplies the current auth token (e.g. a Firebase ID token), or null.
typedef TokenProvider = Future<String?> Function();

/// The ONLY class in the app that makes HTTP calls.
///
/// Rules:
/// * Only repositories (data layer) use it. Widgets and controllers never do.
/// * Every method returns a [Result]; it never throws.
/// * Paths come from `AppUrls`, never typed inline.
class ApiClient {
  ApiClient({required String baseUrl, TokenProvider? tokenProvider, Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: baseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 15),
              sendTimeout: const Duration(seconds: 15),
              headers: {'Accept': 'application/json'},
            ),
          ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await tokenProvider?.call();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  final Dio _dio;

  /// Use as the decoder when a response has no body you care about.
  static void ignoreBody(Object? _) {}

  Future<Result<T>> get<T>(
    String path, {
    required Decoder<T> decode,
    Map<String, Object?>? query,
    CancelToken? cancelToken,
  }) {
    return _send(
      () => _dio.get<Object?>(
        path,
        queryParameters: query,
        cancelToken: cancelToken,
      ),
      decode,
    );
  }

  Future<Result<T>> post<T>(
    String path, {
    required Decoder<T> decode,
    Object? body,
    Map<String, Object?>? query,
    CancelToken? cancelToken,
  }) {
    return _send(
      () => _dio.post<Object?>(
        path,
        data: body,
        queryParameters: query,
        cancelToken: cancelToken,
      ),
      decode,
    );
  }

  Future<Result<T>> put<T>(
    String path, {
    required Decoder<T> decode,
    Object? body,
    Map<String, Object?>? query,
    CancelToken? cancelToken,
  }) {
    return _send(
      () => _dio.put<Object?>(
        path,
        data: body,
        queryParameters: query,
        cancelToken: cancelToken,
      ),
      decode,
    );
  }

  Future<Result<T>> patch<T>(
    String path, {
    required Decoder<T> decode,
    Object? body,
    Map<String, Object?>? query,
    CancelToken? cancelToken,
  }) {
    return _send(
      () => _dio.patch<Object?>(
        path,
        data: body,
        queryParameters: query,
        cancelToken: cancelToken,
      ),
      decode,
    );
  }

  Future<Result<T>> delete<T>(
    String path, {
    Decoder<T>? decode,
    Object? body,
    Map<String, Object?>? query,
    CancelToken? cancelToken,
  }) {
    return _send(
      () => _dio.delete<Object?>(
        path,
        data: body,
        queryParameters: query,
        cancelToken: cancelToken,
      ),
      decode ?? (json) => json as T,
    );
  }

  /// Downloads a file (e.g. Quran audio, after Eid) to [savePath].
  Future<Result<void>> download(
    String url,
    String savePath, {
    ProgressCallback? onProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      await _dio.download(
        url,
        savePath,
        onReceiveProgress: onProgress,
        cancelToken: cancelToken,
      );
      return const Ok(null);
    } on DioException catch (e) {
      return Err(_mapDioError(e));
    }
  }

  Future<Result<T>> _send<T>(
    Future<Response<Object?>> Function() call,
    Decoder<T> decode,
  ) async {
    try {
      final response = await call();
      return Ok(decode(response.data));
    } on DioException catch (e) {
      return Err(_mapDioError(e));
    } on Object catch (e) {
      // A decoder failed: the server sent a shape we did not expect.
      return Err(AppFailure(FailureType.unknown, message: 'Decode failed: $e'));
    }
  }

  AppFailure _mapDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return AppFailure(FailureType.timeout, message: e.message);
      case DioExceptionType.connectionError:
        return AppFailure(FailureType.noInternet, message: e.message);
      case DioExceptionType.cancel:
        return const AppFailure(FailureType.cancelled);
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode;
        final type = switch (code) {
          401 => FailureType.unauthorized,
          403 => FailureType.forbidden,
          404 => FailureType.notFound,
          429 || 503 => FailureType.serverBusy,
          final int c when c >= 500 => FailureType.server,
          _ => FailureType.unknown,
        };
        return AppFailure(type, statusCode: code, message: e.message);
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return AppFailure(FailureType.unknown, message: e.message);
    }
  }
}
