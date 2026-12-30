import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/utils/format_utils.dart';
import '../models/booking_models.dart';
import '../widgets/app_card.dart';

/// The receipt after an order goes through.
class OrderPlacedScreen extends StatelessWidget {
  final Booking booking;
  final bool payOnVisit;

  const OrderPlacedScreen({super.key, required this.booking, required this.payOnVisit});

  @override
  Widget build(BuildContext context) {
    final time = DateTime.tryParse(booking.scheduledTime);
    return Scaffold(
      backgroundColor: AppColors.yellow,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Icon(Icons.check_circle, size: 48, color: AppColors.ink),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text("You're booked", style: AppText.display),
                      const SizedBox(height: AppSpacing.xl),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(booking.serviceName, style: AppText.h2),
                            const SizedBox(height: AppSpacing.md),
                            const Divider(),
                            const SizedBox(height: AppSpacing.sm),
                            if (time != null) _Line('Visit', formatVisit(time)),
                            _Line('Services', '${booking.itemCount}'),
                            _Line(payOnVisit ? 'To pay' : 'Paid', formatCurrency(booking.finalAmount)),
                            if (booking.id.isNotEmpty) _Line('Order', booking.id),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.ink, foregroundColor: AppColors.surface),
                  onPressed: () => Navigator.popUntil(context, (route) => route.isFirst),
                  child: const Text('Done'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final String label;
  final String value;
  const _Line(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: Text(label, style: AppText.bodyMuted)),
          Expanded(flex: 5, child: Text(value, style: AppText.title)),
        ],
      ),
    );
  }
}
