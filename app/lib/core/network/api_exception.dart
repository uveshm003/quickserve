/// Typed errors thrown by the network layer.
///
/// Services and screens catch these instead of inspecting exception message
/// strings. [SessionExpiredException] in particular lets any screen route the
/// user back to login without the old `e.toString().contains('Session expired')`
/// string match.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, [this.statusCode]);

  /// Clean text (no "Exception: " prefix) so it can be shown to the user as-is.
  @override
  String toString() => message;
}

/// Thrown on a missing token or a 401/403 from an authenticated request.
/// The token store is cleared before this is thrown (see [ApiClient]).
class SessionExpiredException extends ApiException {
  const SessionExpiredException([
    String message = 'Session expired. Please login again.',
  ]) : super(message, 401);
}
