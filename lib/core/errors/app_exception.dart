class AppException implements Exception {
  const AppException(this.message, {this.code, this.cause});

  final String message;
  final String? code;
  final Object? cause;

  @override
  String toString() => code == null ? message : '$code: $message';
}

class ConfigurationException extends AppException {
  const ConfigurationException(super.message, {super.code, super.cause});
}

class NetworkFailureException extends AppException {
  const NetworkFailureException(super.message, {super.code, super.cause});
}

class AuthFailureException extends AppException {
  const AuthFailureException(super.message, {super.code, super.cause});
}

class CacheException extends AppException {
  const CacheException(super.message, {super.code, super.cause});
}
