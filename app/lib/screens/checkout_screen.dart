import 'package:flutter/material.dart';

import '../models/cart_models.dart';
import '../models/payment_models.dart';
import '../services/order_api_service.dart';
import '../services/payment_api_service.dart';

class CheckoutScreen extends StatefulWidget {
  final CartSummary summary;

  const CheckoutScreen({
    super.key,
    required this.summary,
  });

  @override
  State<CheckoutScreen> createState() =>
      _CheckoutScreenState();
}

class _CheckoutScreenState
    extends State<CheckoutScreen> {
  bool _loading = true;
  bool _placingOrder = false;

  List<PaymentOption> _options = [];

  String? _selectedPayment;

  bool _autoAssign = true;

  DateTime _scheduledTime =
  DateTime.now().add(
    const Duration(hours: 2),
  );

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  Future<void> _loadPayments() async {
    try {
      final options =
      await PaymentApiService
          .getPaymentOptions();

      if (!mounted) return;

      setState(() {
        _options = options;

        if (options.isNotEmpty) {
          _selectedPayment =
              options.first.code;
        }

        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );

      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate:
      DateTime.now().add(
        const Duration(days: 30),
      ),
      initialDate:
      _scheduledTime,
    );

    if (date == null) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        _scheduledTime,
      ),
    );

    if (time == null) return;

    setState(() {
      _scheduledTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  Future<void> _placeOrder() async {
    if (_selectedPayment == null) {
      return;
    }

    try {
      setState(() {
        _placingOrder = true;
      });

      final response =
      await OrderApiService.placeOrder(
        scheduledTime:
        _scheduledTime,
        paymentMethod:
        _selectedPayment!,
        autoAssign:
        _autoAssign,
      );

      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title:
          const Text('Order Placed'),
          content: Text(
            'Order ID\n${response['orderId']}',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.popUntil(
                  context,
                      (route) =>
                  route.isFirst,
                );
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _placingOrder = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(
          child:
          CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Checkout',
        ),
      ),
      bottomNavigationBar: Padding(
        padding:
        const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed:
          _placingOrder
              ? null
              : _placeOrder,
          child: Text(
            _placingOrder
                ? 'Placing Order...'
                : 'Pay ₹${widget.summary.finalAmount}',
          ),
        ),
      ),
      body: ListView(
        padding:
        const EdgeInsets.all(16),
        children: [
          ListTile(
            title: const Text(
              'Scheduled Time',
            ),
            subtitle: Text(
              _scheduledTime
                  .toString(),
            ),
            trailing: const Icon(
              Icons.calendar_month,
            ),
            onTap:
            _pickDateTime,
          ),

          const SizedBox(
            height: 16,
          ),

          const Text(
            'Payment Method',
            style: TextStyle(
              fontWeight:
              FontWeight.bold,
            ),
          ),

          ..._options.map(
                (option) =>
                RadioListTile<String>(
                  value:
                  option.code,
                  groupValue:
                  _selectedPayment,
                  title: Text(
                    option.displayName,
                  ),
                  onChanged:
                      (value) {
                    setState(() {
                      _selectedPayment =
                          value;
                    });
                  },
                ),
          ),

          const SizedBox(
            height: 16,
          ),

          SwitchListTile(
            value:
            _autoAssign,
            title: const Text(
              'Auto Assign Partner',
            ),
            onChanged:
                (value) {
              setState(() {
                _autoAssign =
                    value;
              });
            },
          ),
        ],
      ),
    );
  }
}