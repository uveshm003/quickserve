import 'dart:async';

import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/session.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/error_utils.dart';
import '../core/utils/format_utils.dart';
import '../services/search_api_service.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_card.dart';
import '../widgets/app_states.dart';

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
  Timer? _debounce;
  String _query = '';
  String? _error;

  /// Null while a search is running.
  List<SearchResult>? _results = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    final query = value.trim();
    if (query == _query) return;
    _debounce?.cancel();
    setState(() {
      _query = query;
      _error = null;
      _results = query.isEmpty ? const [] : null;
    });
    if (query.isNotEmpty) _debounce = Timer(const Duration(milliseconds: 250), _search);
  }

  Future<void> _search() async {
    final query = _query;
    setState(() {
      _error = null;
      _results = null;
    });
    try {
      final results = await SearchApiService.search(query);
      // Ignore stale responses if the query moved on while we awaited.
      if (mounted && query == _query) setState(() => _results = results);
    } on SessionExpiredException {
      if (mounted) goToLogin(context);
    } catch (e) {
      if (mounted && query == _query) setState(() => _error = friendlyMessage(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: TextField(
              controller: _controller,
              autofocus: widget.autofocus,
              textInputAction: TextInputAction.search,
              onChanged: _onChanged,
              decoration: InputDecoration(
                hintText: 'Search for a service',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _controller.clear();
                          _onChanged('');
                        },
                      ),
              ),
            ),
          ),
          Expanded(child: _body()),
        ],
      ),
    );
  }

  Widget _body() {
    final results = _results;
    if (_error != null) return AppErrorView(message: _error!, onRetry: _search);
    if (_query.isEmpty) {
      return const EmptyState(icon: Icons.search, title: 'Find a service', message: 'Type what you need done, like cleaning or AC.');
    }
    if (results == null) return const AppLoader();
    if (results.isEmpty) {
      return EmptyState(icon: Icons.search_off, title: 'Nothing found', message: 'No service in your area matches "$_query".');
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
      itemCount: results.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (_, i) => _ResultCard(results[i]),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final SearchResult result;
  const _ResultCard(this.result);

  @override
  Widget build(BuildContext context) {
    final offering = result.offering;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.md),
      onTap: () => Navigator.pushNamed(context, '/menu', arguments: {'id': result.subcategoryId, 'name': result.name}),
      child: Row(
        children: [
          const IconPlate(Icons.home_repair_service_outlined),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(result.name, style: AppText.title),
                Text(offering == null ? result.category : 'From ${formatCurrency(offering.displayPrice)}', style: AppText.caption),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.muted),
        ],
      ),
    );
  }
}
