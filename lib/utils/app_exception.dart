class AppException implements Exception {
  const AppException(this.message, {this.cause});

  final String message;
  final Object? cause;

  @override
  String toString() => message;
}

String readableError(Object error) {
  if (error is AppException) return error.message;
  final text = error.toString().replaceFirst('Exception: ', '');
  if (text.contains('SocketException') || text.contains('Failed host lookup')) {
    return 'Network unavailable. Check the connection and retry.';
  }
  return text.isEmpty ? 'Something went wrong. Please retry.' : text;
}
