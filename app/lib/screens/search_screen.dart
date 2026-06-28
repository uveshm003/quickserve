import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/theme/app_theme.dart';
import '../models/home_responses.dart';
import '../services/search_api_service.dart';
import '../widgets/app_bottom_nav.dart';

class SearchScreen extends StatefulWidget {
  /// Whether to focus the field on open. Disabled inside the tab shell, where
  /// the screen is built off-stage and would otherwise steal focus.
  final bool autofocus;
  const SearchScreen({super.key, this.autofocus = true});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';
  bool _searching = false;
  List<Offering> _results = const [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _onChanged(String value) async {
    final q = value.trim();
    setState(() => _query = q);

    if (q.isEmpty) {
      setState(() {
        _results = const [];
        _searching = false;
      });
      return;
    }

    setState(() => _searching = true);
    try {
      final results = await SearchApiService.search(q);
      // Ignore stale responses if the query moved on while we awaited.
      if (!mounted || q != _query) return;
      setState(() {
        _results = results;
        _searching = false;
      });
    } on SessionExpiredException {
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false);
      }
    } catch (_) {
      if (!mounted || q != _query) return;
      setState(() {
        _results = const [];
        _searching = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
            child: TextField(
              controller: _controller,
              autofocus: widget.autofocus,
              textInputAction: TextInputAction.search,
              onChanged: _onChanged,
              decoration: InputDecoration(
                hintText: 'Search for a service',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _controller.clear();
                          _onChanged('');
                        },
                      ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_query.isEmpty) {
      return _hint(Icons.search_rounded, 'Find a service',
          'Try "cleaning", "AC", or "plumbing".');
    }
    if (_searching) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.pine500),
      );
    }
    if (_results.isEmpty) {
      return _hint(Icons.search_off_rounded, 'No results',
          'Nothing matched "$_query". Try a different term.');
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: _results.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (_, i) => _ResultRow(_results[i]),
    );
  }

  Widget _hint(IconData icon, String title, String subtitle) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 44, color: AppColors.slate),
            const SizedBox(height: AppSpacing.md),
            Text(title, style: AppText.h2),
            const SizedBox(height: AppSpacing.sm),
            Text(subtitle,
                textAlign: TextAlign.center, style: AppText.bodyMuted),
          ],
        ),
      ),
    );
  }
}

class _ResultRow extends StatelessWidget {
  final Offering offering;
  const _ResultRow(this.offering);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const CircleAvatar(
        backgroundColor: AppColors.pine50,
        child: Icon(Icons.home_repair_service_rounded,
            color: AppColors.pine600, size: 20),
      ),
      title: Text(offering.name, style: AppText.title),
      subtitle: Row(
        children: [
          const Icon(Icons.star_rounded, color: AppColors.star, size: 14),
          const SizedBox(width: 2),
          Text('${offering.rating}  ·  ₹${offering.displayPrice}',
              style: AppText.caption),
        ],
      ),
      trailing:
          const Icon(Icons.chevron_right_rounded, color: AppColors.slate),
      // MOCK: the canned catalog uses placeholder subcategoryIds that the real
      // /menu endpoint won't recognise, so navigating there now would dead-end
      // in an error. Once the real search endpoint lands (returning real
      // subcategoryIds), swap this back to:
      //   Navigator.pushNamed(context, '/menu',
      //       arguments: {'id': offering.subcategoryId, 'name': offering.name});
      onTap: () {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
              SnackBar(content: Text('${offering.name} — opening soon')));
      },
    );
  }
}
