import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/error_utils.dart';
import '../core/utils/format_utils.dart';
import '../models/booking_models.dart';
import '../services/booking_api_service.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_states.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  bool _loading = true;
  String? _error;
  List<Booking> _bookings = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final bookings = await BookingApiService.fetchBookings();
      if (!mounted) return;
      setState(() {
        _bookings = bookings;
        _loading = false;
      });
    } on SessionExpiredException {
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = friendlyMessage(e);
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Bookings')),
      bottomNavigationBar: const AppBottomNav(currentIndex: 1),
      body: _loading
          ? const AppLoader()
          : _error != null
          ? AppErrorView(message: _error!, onRetry: _load)
          : _bookings.isEmpty
          ? _empty()
          : RefreshIndicator(
              onRefresh: _load,
              color: AppColors.pine500,
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: _bookings.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
                itemBuilder: (_, i) => _BookingCard(_bookings[i]),
              ),
            ),
    );
  }

  Widget _empty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: const BoxDecoration(color: AppColors.pine50, shape: BoxShape.circle),
              child: const Icon(Icons.calendar_today_rounded, color: AppColors.pine500, size: 36),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('No bookings yet', style: AppText.h2),
            const SizedBox(height: AppSpacing.sm),
            Text('Your booked services will show up here.', textAlign: TextAlign.center, style: AppText.bodyMuted),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () {
                final shell = ShellScope.maybeOf(context);
                if (shell != null) {
                  shell.onSelect(0);
                } else {
                  Navigator.pushNamedAndRemoveUntil(context, '/home', (r) => false);
                }
              },
              child: const Text('Explore services'),
            ),
          ],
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
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.stone),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(booking.serviceName, style: AppText.title, overflow: TextOverflow.ellipsis),
              ),
              const SizedBox(width: AppSpacing.sm),
              _StatusChip(booking.status),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const Icon(Icons.schedule_rounded, size: 16, color: AppColors.slate),
              const SizedBox(width: AppSpacing.xs),
              Text(_formatSchedule(booking.scheduledTime), style: AppText.caption),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Text('${booking.itemCount} item(s)', style: AppText.caption),
              const Spacer(),
              Text(formatCurrency(booking.finalAmount), style: AppText.mono(15, w: FontWeight.w600)),
            ],
          ),
        ],
      ),
    );
  }

  /// "2026-06-28T10:30:00" -> "28 Jun 2026, 10:30"; "—" if unparseable.
  static String _formatSchedule(String iso) {
    final d = DateTime.tryParse(iso);
    if (d == null) return '—';
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final hh = d.hour.toString().padLeft(2, '0');
    final mm = d.minute.toString().padLeft(2, '0');
    return '${d.day} ${months[d.month - 1]} ${d.year}, $hh:$mm';
  }
}

class _StatusChip extends StatelessWidget {
  final BookingStatus status;
  const _StatusChip(this.status);

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = switch (status) {
      BookingStatus.confirmed => (AppColors.info, AppColors.infoSoft),
      BookingStatus.inProgress => (AppColors.saffron700, AppColors.saffron50),
      BookingStatus.completed => (AppColors.success, AppColors.pine50),
      BookingStatus.cancelled => (AppColors.danger, AppColors.dangerSoft),
      BookingStatus.unknown => (AppColors.slate, AppColors.sand),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Text(
        status.label,
        style: AppText.caption.copyWith(color: fg, fontWeight: FontWeight.w700, fontSize: 11),
      ),
    );
  }
}
