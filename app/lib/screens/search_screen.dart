import 'dart:async';

import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/session.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/error_utils.dart';
import '../services/search_api_service.dart';
import '../widgets/app_states.dart';
import '../widgets/panel.dart';
import '../widgets/price_row.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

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
      body: Column(
        children: [
          Panel(
            color: AppColors.petrol,
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
            child: TextField(
              controller: _controller,
              autofocus: true,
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
    if (_query.isEmpty) return const EmptyState(title: 'Find a service', message: 'Type what you need done, like cleaning or AC.');
    if (results == null) return const RowsLoader();
    if (results.isEmpty) return EmptyState(title: 'Nothing found', message: 'No service in your area matches "$_query".');
    return PanelList(
      children: [
        Panel.rows(
          child: LinedRows(
            children: [
              for (final result in results)
                PriceRow(
                  name: result.name,
                  note: result.offering == null ? result.category : ratingNote(result.offering!.rating, result.offering!.bookingLabel),
                  from: result.offering?.displayPrice,
                  onTap: () => Navigator.pushNamed(context, '/menu', arguments: {'id': result.subcategoryId, 'name': result.name}),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
