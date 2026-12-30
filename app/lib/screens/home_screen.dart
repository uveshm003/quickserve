import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/session.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/error_utils.dart';
import '../core/utils/format_utils.dart';
import '../models/booking_models.dart';
import '../models/offer_models.dart';
import '../services/booking_api_service.dart';
import '../services/cart_state_service.dart';
import '../services/home_api_service.dart';
import '../services/location_service.dart';
import '../services/offers_api_service.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_states.dart';
import '../widgets/banner_panel.dart';
import '../widgets/dock.dart';
import '../widgets/offer_row.dart';
import '../widgets/panel.dart';
import '../widgets/price_row.dart';
import '../widgets/service_list.dart';
import 'location_picker_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Homepage? _page;
  String? _error;

  /// The visit under way, if there is one.
  Booking? _underWay;
  Offer? _offer;

  /// Counts requests, so a slow answer for an area the user has left is ignored.
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _load();
    _loadOffer();
    BookingApiService.revision.addListener(_loadUnderWay);
    _loadUnderWay();
  }

  @override
  void dispose() {
    BookingApiService.revision.removeListener(_loadUnderWay);
    super.dispose();
  }

  // The page is complete without the next two, so when they fail they are left out.

  Future<void> _loadUnderWay() async {
    try {
      final bookings = await BookingApiService.fetchBookings();
      if (mounted) setState(() => _underWay = bookings.where((b) => b.status == BookingStatus.inProgress).firstOrNull);
    } catch (_) {}
  }

  Future<void> _loadOffer() async {
    try {
      final offers = await OffersApiService.fetchOffers();
      if (mounted) setState(() => _offer = offers.firstOrNull);
    } catch (_) {}
  }

  /// Keeps the current page on screen while it refreshes; a failed refresh only shows a message.
  Future<void> _load() async {
    final request = ++_request;
    try {
      final page = await HomeApiService.fetchHomepage();
      if (!mounted || request != _request) return;
      setState(() {
        _page = page;
        _error = null;
      });
    } on SessionExpiredException {
      if (mounted) goToLogin(context);
    } catch (e) {
      if (!mounted || request != _request) return;
      if (_page != null) {
        showMessage(context, friendlyMessage(e));
      } else {
        setState(() => _error = friendlyMessage(e));
      }
    }
  }

  void _reload() {
    setState(() {
      _page = null;
      _error = null;
    });
    _load();
  }

  void _openBookings() {
    final shell = ShellScope.maybeOf(context);
    if (shell != null) {
      shell.onSelect(1);
    } else {
      Navigator.pushNamed(context, '/bookings');
    }
  }

  Future<void> _changeLocation() async {
    final changed = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const LocationPickerScreen()));
    if (changed == true && mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final page = _page;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        toolbarHeight: 32 + MediaQuery.textScalerOf(context).scale(22),
        title: _Area(onTap: _changeLocation),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ValueListenableBuilder(
            valueListenable: CartStateService.revision,
            builder: (context, _, _) => CartStateService.hasItems()
                ? Dock(
                    amount: CartStateService.subtotal(),
                    note: '${formatCount(CartStateService.itemCount(), 'service')}, before tax',
                    action: 'View cart',
                    onPressed: () => Navigator.pushNamed(context, '/cart'),
                    atBottom: false,
                  )
                : const SizedBox.shrink(),
          ),
          const AppBottomNav(currentIndex: 0),
        ],
      ),
      body: Column(
        children: [
          _SearchBox(onTap: () => Navigator.pushNamed(context, '/search')),
          Expanded(
            child: _error != null
                ? AppErrorView(message: _error!, onRetry: _reload)
                : page == null
                ? const RowsLoader()
                : page.isEmpty
                ? EmptyState(
                    title: 'Not in your area yet',
                    message: 'There is nothing to book in ${LocationService.area}. Try another area.',
                    action: FilledButton(onPressed: _changeLocation, child: const Text('Change area')),
                  )
                : PanelList(onRefresh: _load, children: _panels(page)),
          ),
        ],
      ),
    );
  }

  List<Widget> _panels(Homepage page) {
    final underWay = _underWay;
    final offer = _offer;
    return [
      if (underWay != null) _UnderWay(underWay, onTap: _openBookings),
      if (page.categories.isNotEmpty)
        Panel.rows(
          child: Column(
            children: [
              const PanelTitle('Services'),
              ServiceList(categories: page.categories),
            ],
          ),
        ),
      if (page.banners.isNotEmpty) BannerPanel(banners: page.banners),
      for (final section in page.sections)
        if (section.offerings.isNotEmpty) SectionPanel(section: section),
      if (offer != null)
        Panel.rows(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const PanelTitle('Offers'),
              LinedRows(
                children: [
                  OfferRow(offer),
                  ListTile(
                    title: const Text('All offers'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.pushNamed(context, '/offers'),
                  ),
                ],
              ),
            ],
          ),
        ),
    ];
  }
}

/// Where the visit is. Opens the list of areas.
class _Area extends StatelessWidget {
  final VoidCallback onTap;
  const _Area({required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Change area',
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        child: Row(
          children: [
            const Icon(Icons.location_on_outlined, color: AppColors.surface, size: 22),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: LocationService.area),
                    TextSpan(
                      text: '  ${LocationService.city} ${LocationService.pincode}',
                      style: AppText.body.copyWith(color: AppColors.onPetrolSoft),
                    ),
                  ],
                ),
                style: AppText.button.copyWith(fontSize: 18, color: AppColors.surface),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.expand_more, color: AppColors.surface),
          ],
        ),
      ),
    ),
  );
}

/// Opens search. Continues the petrol header.
class _SearchBox extends StatelessWidget {
  final VoidCallback onTap;
  const _SearchBox({required this.onTap});

  @override
  Widget build(BuildContext context) => Panel(
    color: AppColors.petrol,
    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
    child: Semantics(
      button: true,
      child: Material(
        color: AppColors.surface,
        borderRadius: AppRadius.controls,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                const Icon(Icons.search, color: AppColors.ink),
                const SizedBox(width: AppSpacing.md),
                Expanded(child: Text('Search for a service', style: AppText.bodyMuted)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// The visit happening now. The only marigold on the page.
class _UnderWay extends StatelessWidget {
  final Booking booking;
  final VoidCallback onTap;
  const _UnderWay(this.booking, {required this.onTap});

  @override
  Widget build(BuildContext context) {
    final time = DateTime.tryParse(booking.scheduledTime);
    return Panel(
      color: AppColors.marigoldSoft,
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
          child: Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: const BoxDecoration(color: AppColors.marigold, shape: BoxShape.circle),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(booking.status.label, style: AppText.label),
                    Text([booking.serviceName, if (time != null) 'from ${formatTime(time)}'].join(', '), style: AppText.body),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Text('View', style: AppText.button.copyWith(fontSize: 16, color: AppColors.petrol)),
            ],
          ),
        ),
      ),
    );
  }
}
