import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/theme/app_theme.dart';
import '../models/location_models.dart';
import '../services/location_api_service.dart';
import '../services/location_service.dart';
import '../widgets/app_states.dart';

/// Lets the user pick their service area. Pops with `true` when the selection
/// changed, so the caller can refresh location-dependent data.
class LocationPickerScreen extends StatefulWidget {
  const LocationPickerScreen({super.key});

  @override
  State<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends State<LocationPickerScreen> {
  bool _loading = true;
  String? _error;
  List<ServiceableLocation> _all = const [];
  String _query = '';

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
      final all = await LocationApiService.fetchServiceableLocations();
      if (!mounted) return;
      setState(() {
        _all = all;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e is ApiException ? e.message : e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _select(ServiceableLocation loc) async {
    await LocationService.setLocation(
      city: loc.city,
      area: loc.area,
      pincode: loc.pincode,
    );
    if (mounted) Navigator.pop(context, true); // changed
  }

  List<ServiceableLocation> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _all;
    return _all
        .where((l) =>
            l.city.toLowerCase().contains(q) ||
            l.area.toLowerCase().contains(q) ||
            l.pincode.contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final currentKey =
        '${LocationService.city}|${LocationService.area}|${LocationService.pincode}';
    return Scaffold(
      appBar: AppBar(title: const Text('Select location')),
      body: _loading
          ? const AppLoader()
          : _error != null
              ? AppErrorView(message: _error!, onRetry: _load)
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: TextField(
                        onChanged: (v) => setState(() => _query = v),
                        decoration: const InputDecoration(
                          hintText: 'Search city, area or pincode',
                          prefixIcon: Icon(Icons.search_rounded),
                        ),
                      ),
                    ),
                    Expanded(
                      child: _filtered.isEmpty
                          ? Center(
                              child: Text('No matching areas',
                                  style: AppText.bodyMuted))
                          : ListView.separated(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.lg),
                              itemCount: _filtered.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (_, i) {
                                final loc = _filtered[i];
                                final selected = loc.key == currentKey;
                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  leading: Icon(
                                    selected
                                        ? Icons.location_on_rounded
                                        : Icons.location_on_outlined,
                                    color: selected
                                        ? AppColors.pine600
                                        : AppColors.slate,
                                  ),
                                  title: Text('${loc.area}, ${loc.city}',
                                      style: AppText.title),
                                  subtitle: Text(loc.pincode,
                                      style: AppText.caption),
                                  trailing: selected
                                      ? const Icon(Icons.check_rounded,
                                          color: AppColors.pine600)
                                      : null,
                                  onTap: () => _select(loc),
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}
