/// Simulated transport failure from the mock network.
class NetworkException implements Exception {
  const NetworkException([this.message = 'Network request failed']);

  final String message;

  @override
  String toString() => 'NetworkException: $message';
}

/// Business-rule failure returned by the mock API.
class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => 'ApiException: $message';
}
