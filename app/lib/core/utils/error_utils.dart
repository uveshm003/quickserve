import 'dart:async';
import 'dart:io';

import '../network/api_exception.dart';

/// Turns any caught error into clean, user-facing text.
///
/// [ApiException.message] is already clean. Everything else falls back to
/// `toString()`, which for common Dart exceptions is prefixed with the type
/// name followed by "Exception: " *inside* the message (e.g.
/// `SocketException: Failed host lookup: ...`) — stripping that substring
/// with an unanchored `replaceFirst` mangles the text instead of cleaning it.
/// This only strips a literal leading "Exception: " prefix.
String friendlyMessage(Object error) {
  if (error is ApiException) return error.message;
  if (error is SocketException) return "Couldn't reach QuickServe — check your connection and try again.";
  if (error is TimeoutException) return 'That took too long — check your connection and try again.';

  final text = error.toString();
  return text.startsWith('Exception: ') ? text.substring('Exception: '.length) : text;
}
