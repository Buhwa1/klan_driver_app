import 'package:dio/dio.dart';

class AppException implements Exception {
  final String message;
  final int? statusCode;

  const AppException({
    required this.message,
    this.statusCode,
  });

  factory AppException.fromDio(DioException error) {
    final statusCode = error.response?.statusCode;
    final responseData = error.response?.data;

    if (responseData is Map<String, dynamic>) {
      final errorData = responseData['error'];

      if (errorData is Map<String, dynamic>) {
        final message = errorData['message'];

        if (message is String && message.isNotEmpty) {
          return AppException(
            message: message,
            statusCode: statusCode,
          );
        }
      }
    }

    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
        return const AppException(
          message: 'Connection timed out. Please try again.',
        );

      case DioExceptionType.receiveTimeout:
        return const AppException(
          message: 'Server took too long to respond.',
        );

      case DioExceptionType.connectionError:
        return const AppException(
          message: 'Unable to connect. Check your internet connection.',
        );

      case DioExceptionType.badResponse:
        return AppException(
          statusCode: statusCode,
          message: _getStatusMessage(statusCode),
        );

      case DioExceptionType.cancel:
        return const AppException(
          message: 'Request was cancelled.',
        );

      default:
        return const AppException(
          message: 'Something went wrong. Please try again.',
        );
    }
  }

  static String _getStatusMessage(int? statusCode) {
    switch (statusCode) {
      case 400:
        return 'Invalid request.';
      case 401:
        return 'Your session has expired. Please log in again.';
      case 403:
        return 'You are not authorized to perform this action.';
      case 404:
        return 'The requested resource was not found.';
      case 422:
        return 'Some of the submitted information is invalid.';
      case 429:
        return 'Too many requests. Please try again later.';
      case 500:
      case 502:
      case 503:
      case 504:
        return 'Server error. Please try again later.';
      default:
        return 'An unexpected server error occurred.';
    }
  }

  @override
  String toString() => message;
}
