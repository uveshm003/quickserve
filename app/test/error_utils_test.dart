import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:quick_serve_flutter/core/network/api_exception.dart';
import 'package:quick_serve_flutter/core/utils/error_utils.dart';

void main() {
  group('friendlyMessage', () {
    test('returns ApiException.message as-is', () {
      expect(friendlyMessage(const ApiException('Cart not validated')), 'Cart not validated');
    });

    test('maps SocketException to a friendly connectivity message', () {
      final msg = friendlyMessage(const SocketException("Failed host lookup: 'x'"));
      expect(msg, contains('check your connection'));
      expect(msg, isNot(contains('SocketException')));
    });

    test('maps TimeoutException to a friendly timeout message', () {
      final msg = friendlyMessage(TimeoutException('x'));
      expect(msg, contains('check your connection'));
    });

    test('strips a leading "Exception: " prefix only', () {
      expect(friendlyMessage(Exception('Subcategory Id missing')), 'Subcategory Id missing');
    });

    test('does not mangle text that merely contains "Exception: " mid-string', () {
      final err = StateError('Bad state: Exception: nested');
      expect(friendlyMessage(err), err.toString());
    });
  });
}
