import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/format_utils.dart';
import '../models/booking_models.dart';
import '../services/location_service.dart';
import '../widgets/panel.dart';
import '../widgets/whole_words.dart';
import 'help_support_screen.dart';

/// After an order goes through: when the visit is, large, then the receipt.
class OrderPlacedScreen extends StatelessWidget {
  final Booking booking;
  final bool payOnVisit;

  const OrderPlacedScreen({super.key, required this.booking, required this.payOnVisit});

  @override
  Widget build(BuildContext context) {
    final time = DateTime.tryParse(booking.scheduledTime);
    final amount = formatCurrency(booking.finalAmount);
    final big = AppText.display.copyWith(color: AppColors.surface);
    final seeBooking = FilledButton(
      onPressed: () => Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false, arguments: 1),
      child: const Text('See booking'),
    );
    final done = FilledButton.tonal(onPressed: () => Navigator.popUntil(context, (route) => route.isFirst), child: const Text('Done'));

    return Scaffold(
      bottomNavigationBar: Panel(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: SafeArea(
          top: false,
          child: AppLayout.isLargeText(context)
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    seeBooking,
                    const SizedBox(height: AppSpacing.sm),
                    done,
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: seeBooking),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: done),
                  ],
                ),
        ),
      ),
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        // The top stays petrol under the clock and icons while the rest scrolls.
        child: ColoredBox(
          color: AppColors.petrol,
          child: SafeArea(
            bottom: false,
            child: ColoredBox(
              color: AppColors.floor,
              child: ListView(
                children: [
                  Panel(
                    color: AppColors.petrol,
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xxxl, AppSpacing.lg, AppSpacing.xxl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          time == null ? 'Your visit is' : 'Booked. Your visit is on',
                          style: AppText.body.copyWith(color: AppColors.onPetrolSoft, fontSize: 18),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        if (time == null)
                          Text('Booked', style: big)
                        else ...[
                          WholeWords(formatDay(time), style: big),
                          Text(formatTime(time), style: big),
                        ],
                      ],
                    ),
                  ),
                  Panel.rows(
                    child: LinedRows(
                      children: [
                        ValueRow('Service', booking.serviceName),
                        if (booking.itemCount > 1) ValueRow('Services booked', '${booking.itemCount}'),
                        ValueRow('Area', '${LocationService.area} ${LocationService.pincode}'),
                        ValueRow(payOnVisit ? 'To pay in cash' : 'Paid online', amount, valueStyle: AppText.figures(18)),
                        if (booking.id.isNotEmpty) ValueRow('Order', booking.id),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Panel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Before the visit', style: AppText.h2),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          payOnVisit
                              ? 'Keep $amount in cash ready. You pay after the work is done.'
                              : 'Nothing more to pay. Your payment went through.',
                          style: AppText.body,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text('To move or cancel it, call or message us with the order number.', style: AppText.body),
                        Transform.translate(
                          offset: const Offset(-AppSpacing.sm, 0),
                          child: TextButton(
                            onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const HelpSupportScreen())),
                            child: const Text('Contact us'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
