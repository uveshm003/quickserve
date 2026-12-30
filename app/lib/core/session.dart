import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../services/booking_api_service.dart';
import '../services/cart_state_service.dart';
import '../widgets/app_feedback.dart';

/// Sends the user to the login page with nothing behind it. Used when the session has expired; the
/// cart is kept, as the same person usually signs straight back in.
void goToLogin(BuildContext context) => Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);

/// Asks first, then signs out and forgets this person's cart and orders.
Future<void> confirmLogOut(BuildContext context) async {
  final yes = await confirmDialog(
    context,
    title: 'Log out?',
    body: 'You will need your phone to sign in again.',
    action: 'Log out',
    destructive: true,
  );
  if (!yes) return;
  try {
    await AuthService.clearTokens();
  } catch (_) {
    if (context.mounted) showMessage(context, 'Could not log out. Try again.');
    return;
  }
  CartStateService.clearCart();
  BookingApiService.clear();
  if (context.mounted) goToLogin(context);
}
