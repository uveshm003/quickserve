import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/session.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/error_utils.dart';
import '../models/saved_payment_models.dart';
import '../services/saved_payment_service.dart';
import '../widgets/app_states.dart';
import '../widgets/panel.dart';
import '../widgets/whole_words.dart';

/// Payment methods used before. New ones are entered in Razorpay's own checkout.
class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  String? _error;
  List<SavedPaymentMethod>? _methods;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_error != null) setState(() => _error = null);
    try {
      final methods = await SavedPaymentService.fetchMethods();
      if (mounted) setState(() => _methods = methods);
    } on SessionExpiredException {
      if (mounted) goToLogin(context);
    } catch (e) {
      if (mounted) setState(() => _error = friendlyMessage(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final methods = _methods;
    final large = AppLayout.isLargeText(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Payment methods')),
      body: _error != null
          ? AppErrorView(message: _error!, onRetry: _load)
          : methods == null
          ? const RowsLoader(rows: 2)
          : PanelList(
              children: [
                if (methods.isNotEmpty)
                  Panel.rows(
                    child: LinedRows(
                      children: [
                        for (final method in methods)
                          ListTile(
                            title: WholeWords(method.title, style: AppText.title),
                            subtitle: Text(method.isDefault && large ? '${method.subtitle}, default' : method.subtitle),
                            trailing: method.isDefault && !large ? Text('Default', style: AppText.caption) : null,
                          ),
                      ],
                    ),
                  ),
                Panel(child: Text('To use another card or UPI ID, enter it when you pay for a booking.', style: AppText.bodyMuted)),
              ],
            ),
    );
  }
}
