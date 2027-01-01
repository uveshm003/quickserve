import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/session.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/error_utils.dart';
import '../core/utils/format_utils.dart';
import '../models/booking_models.dart';
import '../services/booking_api_service.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_states.dart';
import '../widgets/panel.dart';
import '../widgets/status_track.dart';
import '../widgets/whole_words.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  String? _error;
  List<Booking>? _bookings;

  @override
  void initState() {
    super.initState();
    BookingApiService.revision.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    BookingApiService.revision.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final bookings = await BookingApiService.fetchBookings();
      if (!mounted) return;
      setState(() {
        _bookings = bookings;
        _error = null;
      });
    } on SessionExpiredException {
      if (mounted) goToLogin(context);
    } catch (e) {
      if (!mounted) return;
      if (_bookings != null) {
        showMessage(context, friendlyMessage(e));
      } else {
        setState(() => _error = friendlyMessage(e));
      }
    }
  }

  void _retry() {
    setState(() => _error = null);
    _load();
  }

  void _openHome() {
    final shell = ShellScope.maybeOf(context);
    if (shell != null) {
      shell.onSelect(0);
    } else {
      Navigator.pushNamedAndRemoveUntil(context, '/home', (r) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bookings = _bookings;
    return Scaffold(
      appBar: AppBar(title: const Text('Bookings')),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
      body: _error != null
          ? AppErrorView(message: _error!, onRetry: _retry)
          : bookings == null
          ? const RowsLoader()
          : bookings.isEmpty
          ? EmptyState(
              title: 'No bookings yet',
              message: 'When you book a service, it shows up here.',
              action: FilledButton(onPressed: _openHome, child: const Text('Find a service')),
            )
          : PanelList(onRefresh: _load, children: _groups(bookings)),
    );
  }

  /// Today first, then what is coming, soonest first, then what is over, latest first.
  static List<Widget> _groups(List<Booking> bookings) {
    final now = DateTime.now();
    final midnight = DateTime(now.year, now.month, now.day);
    final today = <Booking>[], ahead = <Booking>[], before = <Booking>[];
    for (final booking in bookings) {
      final time = DateTime.tryParse(booking.scheduledTime);
      final over = booking.status == BookingStatus.completed || booking.status == BookingStatus.cancelled;
      if (booking.status == BookingStatus.inProgress || (!over && DateUtils.isSameDay(time, now))) {
        today.add(booking);
      } else if (over || (time != null && time.isBefore(midnight))) {
        before.add(booking);
      } else {
        ahead.add(booking);
      }
    }
    int byTime(Booking a, Booking b) => a.scheduledTime.compareTo(b.scheduledTime);
    today.sort(byTime);
    ahead.sort(byTime);
    before.sort((a, b) => byTime(b, a));

    return [
      for (final (title, group) in [('Today', today), ('Coming up', ahead), ('Before', before)])
        if (group.isNotEmpty)
          Panel.rows(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PanelTitle(title),
                LinedRows(children: [for (final booking in group) _BookingRow(booking)]),
              ],
            ),
          ),
    ];
  }
}

/// The date in its own column, then what it is, what it costs and how far along it is.
class _BookingRow extends StatelessWidget {
  final Booking booking;
  const _BookingRow(this.booking);

  @override
  Widget build(BuildContext context) {
    final time = DateTime.tryParse(booking.scheduledTime);
    final over = booking.status == BookingStatus.completed || booking.status == BookingStatus.cancelled;
    final payment = booking.paymentMethod.toLowerCase();
    final cash = payment.contains('cod') || payment.contains('cash');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 52),
            child: time == null
                ? const SizedBox.shrink()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${time.day}', style: AppText.figures(26, color: over ? AppColors.inkSoft : AppColors.ink)),
                      Text(formatShortMonth(time), style: AppText.caption),
                    ],
                  ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (AppLayout.isLargeText(context)) ...[
                  WholeWords(booking.serviceName, style: AppText.title),
                  Text(formatCurrency(booking.finalAmount), style: AppText.figures(18)),
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: WholeWords(booking.serviceName, style: AppText.title)),
                      const SizedBox(width: AppSpacing.md),
                      Text(formatCurrency(booking.finalAmount), style: AppText.figures(18)),
                    ],
                  ),
                Text(
                  [if (time != null) '${formatWeekday(time)} ${formatTime(time)}', formatCount(booking.itemCount, 'service')].join(', '),
                  style: AppText.caption,
                ),
                const SizedBox(height: AppSpacing.sm),
                switch (booking.status) {
                  BookingStatus.confirmed || BookingStatus.inProgress => StatusTrack(status: booking.status),
                  BookingStatus.completed => Text(booking.status.label, style: AppText.label.copyWith(color: AppColors.success)),
                  BookingStatus.cancelled => Text(booking.status.label, style: AppText.label.copyWith(color: AppColors.danger)),
                  BookingStatus.unknown => Text('Status not known yet', style: AppText.label),
                },
                if (cash && !over) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text('Pay ${formatCurrency(booking.finalAmount)} in cash after the visit', style: AppText.body),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
