import 'package:flutter/material.dart';

import '../core/constants/api_constants.dart';
import '../core/network/api_exception.dart';
import '../core/session.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/error_utils.dart';
import '../core/utils/format_utils.dart';
import '../models/booking_models.dart';
import '../models/cart_models.dart';
import '../models/order_models.dart';
import '../models/payment_models.dart';
import '../services/booking_api_service.dart';
import '../services/cart_state_service.dart';
import '../services/order_api_service.dart';
import '../services/payment_api_service.dart';
import '../services/razorpay_service.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_states.dart';
import '../widgets/dock.dart';
import '../widgets/panel.dart';
import '../widgets/time_picker_panel.dart';
import 'order_placed_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final CartSummary summary;

  const CheckoutScreen({super.key, required this.summary});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  List<PaymentOption>? _options;
  String? _error;
  String? _payment;
  bool _autoAssign = true;
  bool _placing = false;
  DateTime _time = suggestedTime();

  /// An order that was placed but not paid for. Trying again with the same choices pays for this
  /// one instead of placing a second.
  (PlacedOrder, String)? _unpaid;

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  Future<void> _loadPayments() async {
    setState(() {
      _error = null;
      _options = null;
    });
    try {
      final options = await PaymentApiService.getPaymentOptions();
      if (!mounted) return;
      setState(() {
        _options = options;
        _payment = options.where((o) => o.enabled).firstOrNull?.code;
      });
    } on SessionExpiredException {
      if (mounted) goToLogin(context);
    } catch (e) {
      if (mounted) setState(() => _error = friendlyMessage(e));
    }
  }

  Future<void> _pickTime() async {
    final now = DateTime.now();
    final window = MediaQuery.sizeOf(context);
    final small = window.width < 340 || window.height < 400;
    final date = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: DateTime(now.year, now.month, now.day + daysAhead),
      initialDate: _time.isBefore(now) ? now : _time,
      // The days sit in a grid that does not grow, so larger text would be cut off.
      builder: (_, child) => MediaQuery.withClampedTextScaling(maxScaleFactor: small ? 1 : 1.3, child: child!),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_time),
      builder: (_, child) => MediaQuery.withClampedTextScaling(maxScaleFactor: window.height < 500 ? 1 : 1.5, child: child!),
    );
    if (time == null || !mounted) return;

    final picked = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    if (isTooSoon(picked)) {
      showMessage(context, 'Pick a time at least an hour from now.');
      return;
    }
    setState(() => _time = picked);
  }

  bool get _isCash {
    final p = (_payment ?? '').toLowerCase();
    return p.contains('cod') || p.contains('cash');
  }

  Future<void> _placeOrder() async {
    final payment = _payment;
    if (payment == null || _placing) return;
    if (isTooSoon(_time)) {
      showMessage(context, 'That time is too close now. Pick a later one.');
      return;
    }

    setState(() => _placing = true);
    try {
      final choices = '$_time|$payment|$_autoAssign';
      final unpaid = _unpaid;
      final order = unpaid != null && unpaid.$2 == choices
          ? unpaid.$1
          : await OrderApiService.placeOrder(summary: widget.summary, scheduledTime: _time, paymentMethod: payment, autoAssign: _autoAssign);

      if (order.paymentRequired ?? !_isCash) {
        _unpaid = (order, choices);
        final paid = await _pay(order);
        if (!mounted || !paid) return;
      }
      if (!mounted) return;
      _finish(order, payment);
    } on SessionExpiredException {
      if (mounted) goToLogin(context);
    } catch (e) {
      if (mounted) showMessage(context, friendlyMessage(e));
    } finally {
      if (mounted) setState(() => _placing = false);
    }
  }

  /// Opens Razorpay. The backend confirms the payment through its webhook.
  Future<bool> _pay(PlacedOrder order) async {
    final key = order.razorpayKey.isEmpty ? RazorpayConfig.keyId : order.razorpayKey;
    if (key.isEmpty) throw const ApiException('Online payment is not set up yet. Choose cash instead.');

    final amount = order.finalAmount > 0 ? order.finalAmount : widget.summary.finalAmount;
    final razorpay = RazorpayService();
    try {
      final result = await razorpay.open(
        keyId: key,
        amountPaise: amount * 100,
        orderId: order.razorpayOrderId.isEmpty ? null : order.razorpayOrderId,
        description: 'QuickServe booking',
      );
      if (!result.success && mounted) showMessage(context, result.error ?? 'Payment cancelled');
      return result.success;
    } finally {
      razorpay.dispose();
    }
  }

  void _finish(PlacedOrder order, String payment) {
    final items = widget.summary.items;
    final booking = Booking(
      id: order.orderId,
      serviceName: items.length == 1 ? items.first.offeringName : '${items.first.offeringName} and ${items.length - 1} more',
      status: BookingStatus.confirmed,
      scheduledTime: _time.toIso8601String(),
      itemCount: items.fold(0, (sum, i) => sum + i.quantity),
      finalAmount: order.finalAmount > 0 ? order.finalAmount : widget.summary.finalAmount,
      paymentMethod: payment,
    );
    BookingApiService.recordPlaced(booking);
    CartStateService.clearCart();
    // Leaves nothing to go back to, so the same order cannot be placed twice.
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute<void>(
        builder: (_) => OrderPlacedScreen(booking: booking, payOnVisit: _isCash),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final options = _options;
    return PopScope(
      // The order is already on its way to the server.
      canPop: !_placing,
      child: Scaffold(
        appBar: AppBar(title: const Text('Book your visit')),
        bottomNavigationBar: options == null
            ? null
            : Dock(
                amount: widget.summary.finalAmount,
                note: formatVisit(_time),
                action: _isCash || _payment == null ? 'Place order' : 'Pay and book',
                busy: _placing,
                onPressed: _payment == null ? null : _placeOrder,
              ),
        body: _error != null
            ? AppErrorView(message: _error!, onRetry: _loadPayments)
            : options == null
            ? const RowsLoader()
            : AbsorbPointer(absorbing: _placing, child: _form(options)),
      ),
    );
  }

  Widget _form(List<PaymentOption> options) => PanelList(
    children: [
      TimePickerPanel(value: _time, onChanged: (time) => setState(() => _time = time), onAnotherTime: _pickTime),
      Panel.rows(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PanelTitle('Payment'),
            if (options.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
                child: Text('There is no way to pay right now. Try again later.', style: AppText.bodyMuted),
              )
            else
              RadioGroup<String>(
                groupValue: _payment,
                onChanged: (value) => setState(() => _payment = value),
                child: LinedRows(
                  children: [
                    for (final option in options)
                      RadioListTile<String>(
                        value: option.code,
                        enabled: option.enabled,
                        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                        title: Text(option.displayName, style: AppText.title.copyWith(color: option.enabled ? AppColors.ink : AppColors.inkSoft)),
                        subtitle: option.enabled ? null : const Text('Not available right now'),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
      Panel.rows(
        child: CheckboxListTile(
          value: _autoAssign,
          contentPadding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.xs, 0),
          title: Text('Choose the professional for me', style: AppText.title),
          subtitle: Text('We send the best rated one who is free', style: AppText.caption),
          onChanged: (value) => setState(() => _autoAssign = value ?? false),
        ),
      ),
      Panel.rows(
        child: Column(
          children: [
            for (final item in widget.summary.items)
              ValueRow(
                [item.offeringName, item.offeringExtraLabel, if (item.quantity > 1) '${item.quantity} times'].where((t) => t.isNotEmpty).join(', '),
                formatCurrency(item.totalPrice),
                labelStyle: AppText.body,
                valueStyle: AppText.figures(17),
              ),
            ValueRow('Tax', formatCurrency(widget.summary.totalTax), valueStyle: AppText.figures(17)),
            ValueRow('Total', formatCurrency(widget.summary.finalAmount), labelStyle: AppText.title, valueStyle: AppText.figures(20)),
          ],
        ),
      ),
    ],
  );
}
