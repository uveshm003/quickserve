import 'package:flutter/material.dart';

import '../core/constants/api_constants.dart';
import '../core/network/api_exception.dart';
import '../core/theme/app_theme.dart';
import '../models/cart_models.dart';
import '../models/payment_models.dart';
import '../services/order_api_service.dart';
import '../services/payment_api_service.dart';
import '../services/razorpay_service.dart';
import '../widgets/pay_bar.dart';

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
    } on SessionExpiredException {
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false);
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(e is ApiException ? e.message : e.toString()),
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

    if (date == null || !mounted) return;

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

  bool get _isCod {
    final p = _selectedPayment?.toLowerCase() ?? '';
    return p.contains('cod') || p.contains('cash');
  }

  /// Defensively pull Razorpay order details out of the placeOrder response,
  /// checking the common shapes a backend might use. Falls back to the
  /// configured key and the cart total when fields are absent.
  ({String key, String? orderId, int amountPaise}) _razorpayDetails(
      Map<String, dynamic> response) {
    // Look one level deep into a nested `data`/`payment` object too.
    final nested = <Map<String, dynamic>>[
      response,
      if (response['data'] is Map<String, dynamic>) response['data'],
      if (response['payment'] is Map<String, dynamic>) response['payment'],
    ];
    String? pick(List<String> keys) {
      for (final m in nested) {
        for (final k in keys) {
          final v = m[k];
          if (v != null) return v.toString();
        }
      }
      return null;
    }

    final orderId =
        pick(['razorpayOrderId', 'razorpay_order_id', 'rzpOrderId']);
    final key = pick(['razorpayKeyId', 'razorpayKey', 'key', 'rzpKey']) ??
        RazorpayConfig.keyId;
    final amountStr = pick(['amount', 'amountPayable', 'razorpayAmount']);
    final amountPaise = int.tryParse(amountStr ?? '') ??
        (widget.summary.finalAmount * 100).round();
    return (key: key, orderId: orderId, amountPaise: amountPaise);
  }

  Future<void> _placeOrder() async {
    if (_selectedPayment == null) return;

    setState(() => _placingOrder = true);
    try {
      // Backend creates the order (and, for online methods, the Razorpay order).
      final response = await OrderApiService.placeOrder(
        scheduledTime: _scheduledTime,
        paymentMethod: _selectedPayment!,
        autoAssign: _autoAssign,
      );

      // Online methods → open Razorpay before confirming success.
      if (!_isCod) {
        final pay = _razorpayDetails(response);
        if (pay.key.isEmpty) {
          throw Exception(
              'Razorpay key not configured. Pass --dart-define=RAZORPAY_KEY_ID=…');
        }
        final service = RazorpayService();
        final result = await service.open(
          keyId: pay.key,
          amountPaise: pay.amountPaise,
          orderId: pay.orderId,
          description: 'QuickServe booking',
        );
        service.dispose();

        if (!result.success) {
          if (!mounted) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(
                content: Text(result.error ?? 'Payment cancelled')));
          return;
        }
        // TODO(backend): verify result.paymentId/orderId/signature server-side.
      }

      if (!mounted) return;
      _showOrderPlaced(response['orderId']?.toString());
    } on SessionExpiredException {
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false);
      }
    } catch (e) {
      if (!mounted) return;
      final msg =
          e is ApiException ? e.message : e.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(msg)));
    } finally {
      if (mounted) setState(() => _placingOrder = false);
    }
  }

  void _showOrderPlaced(String? orderId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        icon: Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            color: AppColors.pine500,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_rounded, color: Colors.white, size: 30),
        ),
        title: const Text('Booking confirmed'),
        content: Text(
          orderId == null ? 'Your order has been placed.' : 'Order ID: $orderId',
          textAlign: TextAlign.center,
          style: AppText.bodyMuted,
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              child: const Text('Done'),
            ),
          ),
        ],
      ),
    );
  }

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  static const _weekdays = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
  ];

  String _formatSchedule(DateTime dt) {
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final ampm = dt.hour < 12 ? 'AM' : 'PM';
    final m = dt.minute.toString().padLeft(2, '0');
    return '${_weekdays[dt.weekday - 1]}, ${dt.day} ${_months[dt.month - 1]}'
        ' · $h:$m $ampm';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Checkout')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      bottomNavigationBar: PayBar(
        label: 'Total payable',
        amount: widget.summary.finalAmount,
        cta: _placingOrder ? 'Placing order…' : 'Place order',
        busy: _placingOrder,
        onPressed: _placeOrder,
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          _sectionTitle('When should we come?'),
          const SizedBox(height: AppSpacing.sm),
          InkWell(
            onTap: _pickDateTime,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.stone),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.pine50,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: const Icon(Icons.event_rounded,
                        color: AppColors.pine600, size: 22),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Scheduled time', style: AppText.caption),
                        const SizedBox(height: 2),
                        Text(_formatSchedule(_scheduledTime),
                            style: AppText.title),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded,
                      color: AppColors.slate),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _sectionTitle('Payment method'),
          const SizedBox(height: AppSpacing.sm),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.stone),
            ),
            child: RadioGroup<String>(
              groupValue: _selectedPayment,
              onChanged: (value) => setState(() => _selectedPayment = value),
              child: Column(
                children: [
                  for (var j = 0; j < _options.length; j++) ...[
                    if (j > 0)
                      const Divider(height: 1, indent: AppSpacing.lg),
                    RadioListTile<String>(
                      value: _options[j].code,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md),
                      activeColor: AppColors.pine500,
                      title:
                          Text(_options[j].displayName, style: AppText.title),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.stone),
            ),
            child: SwitchListTile(
              value: _autoAssign,
              contentPadding: EdgeInsets.zero,
              activeThumbColor: Colors.white,
              activeTrackColor: AppColors.pine500,
              title: Text('Auto-assign a professional', style: AppText.title),
              subtitle: Text('We pick the best-rated pro for your slot',
                  style: AppText.caption),
              onChanged: (value) => setState(() => _autoAssign = value),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) =>
      Text(text, style: AppText.h2.copyWith(fontSize: 16));
}