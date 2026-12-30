import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/session.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/error_utils.dart';
import '../services/home_api_service.dart';
import '../services/location_service.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_states.dart';
import '../widgets/banner_carousel.dart';
import '../widgets/category_grid.dart';
import '../widgets/section_row.dart';
import 'location_picker_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Homepage? _page;
  String? _error;

  /// Counts requests, so a slow answer for an area the user has left is ignored.
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _load();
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

  void _openSearch() {
    final shell = ShellScope.maybeOf(context);
    if (shell != null) {
      shell.onSelect(2);
    } else {
      Navigator.pushNamed(context, '/search');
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
        toolbarHeight: 32 + MediaQuery.textScalerOf(context).scale(40),
        title: Semantics(
          button: true,
          label: 'Change area',
          child: InkWell(
            onTap: _changeLocation,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
              child: Row(
                children: [
                  const Icon(Icons.location_on, color: AppColors.yellow, size: 24),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          LocationService.area,
                          style: AppText.title.copyWith(color: AppColors.surface),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${LocationService.city} ${LocationService.pincode}',
                          style: AppText.caption.copyWith(color: AppColors.onInkMuted),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.expand_more, color: AppColors.surface),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
      body: _error != null
          ? AppErrorView(message: _error!, onRetry: _reload)
          : page == null
          ? const AppLoader()
          : RefreshIndicator(
              onRefresh: _load,
              color: AppColors.ink,
              child: ListView(
                padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
                children: [
                  _SearchBox(onTap: _openSearch),
                  if (page.isEmpty)
                    EmptyState(
                      icon: Icons.location_off_outlined,
                      title: 'Not in your area yet',
                      message: 'There is nothing to book in ${LocationService.area}. Try another area.',
                      action: OutlinedButton(onPressed: _changeLocation, child: const Text('Change area')),
                    )
                  else ...[
                    const SizedBox(height: AppSpacing.lg),
                    BannerCarousel(banners: page.banners),
                    if (page.categories.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.fromLTRB(AppSpacing.lg, page.banners.isEmpty ? 0 : AppSpacing.xxl, AppSpacing.lg, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('What do you need done?', style: AppText.h2),
                            const SizedBox(height: AppSpacing.md),
                            CategoryGrid(categories: page.categories),
                          ],
                        ),
                      ),
                    for (final section in page.sections) SectionRow(section: section),
                  ],
                ],
              ),
            ),
    );
  }
}

/// Opens the Search tab. Continues the black header.
class _SearchBox extends StatelessWidget {
  final VoidCallback onTap;
  const _SearchBox({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.ink,
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.xs, AppSpacing.lg, AppSpacing.lg),
      child: Material(
        color: AppColors.surface,
        borderRadius: AppRadius.card,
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
    );
  }
}
