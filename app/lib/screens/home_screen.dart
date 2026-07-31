import 'package:flutter/material.dart';
import '../core/network/api_exception.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/error_utils.dart';
import '../models/home_responses.dart';
import '../services/auth_service.dart';
import '../services/home_api_service.dart';
import '../services/location_service.dart';
import 'location_picker_screen.dart';
import '../widgets/app_states.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/banner_coursel.dart';
import '../widgets/category_grid.dart';
import '../widgets/section_row.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _loading = true;
  String? _error;

  List<BannerItem> _banners = [];
  List<HomeSection> _sections = [];
  List<Category> _categories = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final data = await HomeApiService.fetchHomepage();

      setState(() {
        // Parse + sort banners by displayOrder
        _banners = (data['banners'] as List? ?? []).map((b) => BannerItem.fromJson(b)).toList()
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

        // Parse + sort sections by displayOrder
        _sections = (data['sections'] as List? ?? []).map((s) => HomeSection.fromJson(s)).toList()
          ..sort((a, b) => a.displayOrder.compareTo(b.displayOrder));

        // Parse + sort categories by sortOrder
        _categories = (data['categories'] as List? ?? []).map((c) => Category.fromJson(c)).toList()
          ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

        _loading = false;
      });
    } on SessionExpiredException {
      // Session gone — clear the stack and return to login.
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false);
      }
    } catch (e) {
      setState(() {
        _error = friendlyMessage(e);
        _loading = false;
      });
    }
  }

  void _openSearch() {
    final shell = ShellScope.maybeOf(context);
    if (shell != null) {
      shell.onSelect(2);
      return;
    }
    Navigator.pushNamed(context, '/search');
  }

  Future<void> _changeLocation() async {
    final changed = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const LocationPickerScreen()));
    if (changed == true && mounted) {
      setState(() => _loading = true);
      await _loadData();
    }
  }

  void _showAccountSheet() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: AppColors.stone, borderRadius: BorderRadius.circular(2)),
            ),
            ListTile(
              leading: const Icon(Icons.location_on_outlined, color: AppColors.pine600),
              title: const Text('Service location'),
              subtitle: Text('${LocationService.area}, ${LocationService.city} ${LocationService.pincode}'),
            ),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: AppColors.danger),
              title: Text('Log out', style: AppText.title.copyWith(color: AppColors.danger)),
              onTap: () {
                Navigator.pop(context);
                _logout();
              },
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ),
      ),
    );
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to sign in again to book services.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Log out', style: AppText.title.copyWith(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await AuthService.clearTokens();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    // ── Loading ─────────────────────────────────────────────────────────────
    // Keep the bottom nav in every state so the user is never stranded if the
    // homepage is slow or fails (matters now that all tabs share one shell).
    if (_loading) {
      return const Scaffold(body: AppLoader(), bottomNavigationBar: AppBottomNav(currentIndex: 0));
    }

    // ── Error ───────────────────────────────────────────────────────────────
    if (_error != null) {
      return Scaffold(
        bottomNavigationBar: const AppBottomNav(currentIndex: 0),
        body: AppErrorView(
          message: _error!,
          onRetry: () {
            setState(() {
              _loading = true;
              _error = null;
            });
            _loadData();
          },
        ),
      );
    }

    // ── Main page ───────────────────────────────────────────────────────────
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        titleSpacing: AppSpacing.lg,
        title: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _changeLocation,
          child: Row(
            children: [
              const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 22),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(LocationService.city, style: AppText.title, overflow: TextOverflow.ellipsis),
                        ),
                        const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.ink700, size: 20),
                      ],
                    ),
                    Text('${LocationService.area}, ${LocationService.pincode}', style: AppText.caption, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          GestureDetector(
            onTap: _showAccountSheet,
            child: Container(
              margin: const EdgeInsets.only(right: AppSpacing.lg),
              width: 48,
              height: 48,
              decoration: const BoxDecoration(color: AppColors.sand, shape: BoxShape.circle),
              child: const Icon(Icons.person_outline_rounded, color: AppColors.slate, size: 22),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 0),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() => _loading = true);
          await _loadData();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 0. Search bar
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.md),
                child: Material(
                  color: AppColors.sand,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    onTap: _openSearch,
                    child: Container(
                      height: 50,
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                      child: Row(
                        children: [
                          const Icon(Icons.search_rounded, color: AppColors.slate, size: 20),
                          const SizedBox(width: AppSpacing.md),
                          Text('Search a service or pro', style: AppText.bodyMuted.copyWith(fontSize: 15)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              if (_banners.isEmpty && _sections.isEmpty && _categories.isEmpty)
                _NoServicesHere(onChangeLocation: _changeLocation)
              else ...[
                // 1. Banner carousel
                BannerCarousel(banners: _banners),

                // 2. Categories grid (tap → bottom sheet)
                if (_categories.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 0),
                    child: Text('Our services', style: AppText.h2),
                  ),
                  CategoryGrid(categories: _categories),
                ],

                // 3. Section rows (Most Booked, Men's Saloon etc.)
                ..._sections.map((s) => SectionRow(section: s)),
              ],

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown when the homepage responds with no banners, categories, or sections
/// for the selected location — a serviceable-but-content-thin area.
class _NoServicesHere extends StatelessWidget {
  final VoidCallback onChangeLocation;
  const _NoServicesHere({required this.onChangeLocation});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl, vertical: AppSpacing.xxxl),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: const BoxDecoration(color: AppColors.pine50, shape: BoxShape.circle),
            child: const Icon(Icons.home_work_outlined, color: AppColors.pine600, size: 36),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text('No services here yet', style: AppText.h2, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.sm),
          Text(
            "We're not live in this area yet. Try a different location.",
            textAlign: TextAlign.center,
            style: AppText.bodyMuted,
          ),
          const SizedBox(height: AppSpacing.lg),
          OutlinedButton(onPressed: onChangeLocation, child: const Text('Change location')),
        ],
      ),
    );
  }
}
