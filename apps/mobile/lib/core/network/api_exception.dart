enum ApiExceptionType {
  badRequest,
  unauthorized,
  forbidden,
  notFound,
  conflict,
  validation,
  server,
  network,
  timeout,
  parsing,
  unknown,
}

class ApiException implements Exception {
  const ApiException({
    required this.message,
    required this.type,
    this.statusCode,
    this.details,
  });

  final String message;
  final ApiExceptionType type;
  final int? statusCode;
  final Object? details;

  factory ApiException.fromStatusCode({
    required int statusCode,
    String? message,
    Object? details,
  }) {
    final type = switch (statusCode) {
      400 => ApiExceptionType.badRequest,
      401 => ApiExceptionType.unauthorized,
      403 => ApiExceptionType.forbidden,
      404 => ApiExceptionType.notFound,
      409 => ApiExceptionType.validation,
      >= 500 => ApiExceptionType.server,
      _ => ApiExceptionType.unknown,
    };

    return ApiException(
      message: message ?? _defaultMessage(type),
      type: type,
      statusCode: statusCode,
      details: details,
    );
  }
  static String _defaultMessage(ApiExceptionType type) {
    return switch (type) {
      ApiExceptionType.badRequest => 'The request was invalid.',
      ApiExceptionType.unauthorized => 'Authentication is required.',
      ApiExceptionType.forbidden =>
        'You do not have permission to perform this action.',
      ApiExceptionType.notFound => 'The requested resource was not found.',
      ApiExceptionType.conflict => 'The request conflicts with existing data.',
      ApiExceptionType.validation => 'One or more fields failed validation.',
      ApiExceptionType.server => 'The server encountered an error.',
      ApiExceptionType.network => 'Unable to connect to the server.',
      ApiExceptionType.timeout => 'The request timed out.',
      ApiExceptionType.parsing => 'The server returned an invalid response.',
      ApiExceptionType.unknown => 'An unexpected error occurred.',
    };
  }

  @override
  String toString() {
    return 'ApiException('
        'type: $type, '
        'statusCode: $statusCode '
        'message: $message '
        ')';
  }
}
