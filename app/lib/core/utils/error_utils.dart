import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../network/api_exception.dart';

/// Turns any caught error into clean, user-facing text.
///
/// [ApiException.message] is already clean. Everything else falls back to
/// `toString()` without a leading "Exception: ".
String friendlyMessage(Object error) {
  if (error is ApiException) return error.message;
  if (error is TimeoutException) return 'That took too long. Check your connection and try again.';
  if (error is SocketException || error is http.ClientException || error is HandshakeException) {
    return 'Could not reach QuickServe. Check your connection and try again.';
  }
  // Programming and platform errors say nothing useful to the person using the app.
  if (error is Error || error is PlatformException || error is FormatException) return 'Something went wrong on our side. Try again in a moment.';

  final text = error.toString();
  return text.startsWith('Exception: ') ? text.substring('Exception: '.length) : text;
}
