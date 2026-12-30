import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/session.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/error_utils.dart';
import '../core/utils/format_utils.dart';
import '../models/booking_models.dart';
import '../services/booking_api_service.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_card.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_states.dart';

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
          ? const AppLoader()
          : bookings.isEmpty
          ? EmptyState(
              icon: Icons.event_note_outlined,
              title: 'No bookings yet',
              message: 'When you book a service, it shows up here.',
              action: ElevatedButton(onPressed: _openHome, child: const Text('Find a service')),
            )
          : RefreshIndicator(
              onRefresh: _load,
              color: AppColors.ink,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: bookings.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                itemBuilder: (_, i) => _BookingCard(bookings[i]),
              ),
            ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final Booking booking;
  const _BookingCard(this.booking);

  @override
  Widget build(BuildContext context) {
    final time = DateTime.tryParse(booking.scheduledTime);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _status(booking.status),
          const SizedBox(height: AppSpacing.sm),
          Text(booking.serviceName, style: AppText.title.copyWith(fontSize: 17)),
          if (time != null) Text(formatVisit(time), style: AppText.bodyMuted),
          const SizedBox(height: AppSpacing.md),
          const Divider(),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(child: Text(formatCount(booking.itemCount, 'service'), style: AppText.bodyMuted)),
              Text(formatCurrency(booking.finalAmount), style: AppText.figures(17)),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _status(BookingStatus status) => switch (status) {
    BookingStatus.confirmed => AppTag(status.label, color: AppColors.info, background: AppColors.infoSoft),
    BookingStatus.inProgress => AppTag(status.label),
    BookingStatus.completed => AppTag(status.label, color: AppColors.success, background: AppColors.successSoft),
    BookingStatus.cancelled => AppTag(status.label, color: AppColors.danger, background: AppColors.dangerSoft),
    BookingStatus.unknown => AppTag(status.label, background: AppColors.fill),
  };
}
