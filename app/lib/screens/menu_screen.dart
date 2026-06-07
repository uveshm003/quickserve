import 'package:flutter/material.dart';

import '../models/menu_models.dart';
import '../services/menu_api_service.dart';
import '../widgets/menu/offering_card.dart';
import '../widgets/menu/offering_detail_sheet.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  bool _loading = true;
  String? _error;
  MenuResponse? _menu;
  bool _loaded = false;

  Future<void> _loadMenu() async {
    try {
      final args = ModalRoute.of(context)?.settings.arguments
      as Map<String, dynamic>?;

      final subcategoryId = args?['id'];

      if (subcategoryId == null) {
        throw Exception('Subcategory Id missing');
      }

      final menu =
      await MenuApiService.fetchMenu(subcategoryId);

      if (!mounted) return;

      setState(() {
        _menu = menu;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_loaded) {
      _loaded = true;
      _loadMenu();
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments
    as Map<String, dynamic>?;

    final title = args?['name'] ?? 'Services';

    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(title),
        ),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(_error!),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _menu!.offerings.length,
        itemBuilder: (context, index) {
          final offering = _menu!.offerings[index];

          return OfferingCard(
            offering: offering,
            onViewDetails: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                useSafeArea: true,
                builder: (_) => OfferingDetailSheet(
                  offering: offering,
                ),
              );
            },
          );
        },
      ),
    );
  }
}