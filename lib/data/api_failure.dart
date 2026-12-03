import 'package:dio/dio.dart';

sealed class ApiFailure implements Exception {
  const ApiFailure();

  factory ApiFailure.from(Object error){
    if(error is! DioException){
      return const MalformedResponse();
    }

    if(error.error is FormatException){
      return const MalformedResponse();
    }

    switch(error.type){
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const RequestTimeout();
      case DioExceptionType.connectionError:
      case DioExceptionType.unknown:
        return const NetworkUnreachable();
      case DioExceptionType.cancel:
        return const NetworkUnreachable();
      case DioExceptionType.badCertificate:
        return const NetworkUnreachable();
      case DioExceptionType.badResponse:
        return ApiFailure.fromStatus(
          error.response?.statusCode ?? 0,
          retryAfter: _retryAfter(error.response),
        );
    }
  }

  factory ApiFailure.fromStatus(int statusCode, {Duration? retryAfter}){
    if(statusCode == 401 || statusCode == 403){
      return const Unauthorized();
    }
    if(statusCode == 429){
      return RateLimited(retryAfter: retryAfter);
    }
    return ServerFailure(statusCode: statusCode);
  }

  static Duration? _retryAfter(Response<dynamic>? response){
    final value = response?.headers.value('retry-after');
    final seconds = int.tryParse(value ?? '');
    return seconds == null ? null : Duration(seconds: seconds);
  }
}

final class NetworkUnreachable extends ApiFailure {
  const NetworkUnreachable();
}

final class RequestTimeout extends ApiFailure {
  const RequestTimeout();
}

final class RateLimited extends ApiFailure {
  const RateLimited({this.retryAfter});
  final Duration? retryAfter;
}

final class Unauthorized extends ApiFailure {
  const Unauthorized();
}

final class ServerFailure extends ApiFailure {
  const ServerFailure({required this.statusCode});
  final int statusCode;
}

final class MalformedResponse extends ApiFailure {
  const MalformedResponse();
}
