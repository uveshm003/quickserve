import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/session.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/error_utils.dart';
import '../models/location_models.dart';
import '../services/location_api_service.dart';
import '../services/location_service.dart';
import '../widgets/app_states.dart';
import '../widgets/panel.dart';

/// Lets the user pick their service area. Pops with `true` when the selection
/// changed, so the caller can refresh location-dependent data.
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  String? _error;
  List<ServiceableLocation>? _all;
  String _query = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_error != null) setState(() => _error = null);
    try {
      final all = await LocationApiService.fetchServiceableLocations();
      if (mounted) setState(() => _all = all);
    } on SessionExpiredException {
      if (mounted) goToLogin(context);
    } catch (e) {
      if (mounted) setState(() => _error = friendlyMessage(e));
    }
  }

  Future<void> _select(ServiceableLocation loc) async {
    if (_saving) return;
    if (_isCurrent(loc)) {
      Navigator.pop(context, false);
      return;
    }
    _saving = true;
    await LocationService.setLocation(city: loc.city, area: loc.area, pincode: loc.pincode);
    if (mounted) Navigator.pop(context, true);
  }

  static bool _isCurrent(ServiceableLocation l) => l.key == '${LocationService.city}|${LocationService.area}|${LocationService.pincode}';

  @override
  Widget build(BuildContext context) {
    final all = _all;
    return Scaffold(
      appBar: AppBar(title: const Text('Your area')),
      body: _error != null
          ? AppErrorView(message: _error!, onRetry: _load)
          : all == null
          ? const RowsLoader()
          : _list([
              for (final l in all)
                if ('${l.area} ${l.city} ${l.pincode}'.toLowerCase().contains(_query)) l,
            ]),
    );
  }

  Widget _list(List<ServiceableLocation> areas) => Column(
    children: [
      Panel(
        color: AppColors.petrol,
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
        child: TextField(
          onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
          decoration: const InputDecoration(hintText: 'Area, city or pincode', prefixIcon: Icon(Icons.search)),
        ),
      ),
      Expanded(
        child: areas.isEmpty
            ? const EmptyState(title: 'We are not there yet', message: 'Try another area.')
            : PanelList(
                children: [
                  Panel.rows(
                    child: LinedRows(
                      children: [
                        for (final loc in areas)
                          ListTile(
                            title: Text(loc.area),
                            subtitle: Text('${loc.city} ${loc.pincode}'),
                            selected: _isCurrent(loc),
                            selectedColor: AppColors.ink,
                            selectedTileColor: AppColors.wash,
                            trailing: _isCurrent(loc) ? const Icon(Icons.check, color: AppColors.petrol, semanticLabel: 'Current area') : null,
                            onTap: () => _select(loc),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    ],
  );
}
