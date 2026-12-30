import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import '../models/address_models.dart';
import '../services/address_service.dart';
import '../widgets/app_card.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_states.dart';

class SavedAddressesScreen extends StatefulWidget {
  const SavedAddressesScreen({super.key});

  @override
  State<SavedAddressesScreen> createState() => _SavedAddressesScreenState();
}

class _SavedAddressesScreenState extends State<SavedAddressesScreen> {
  Future<void> _add() async {
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const _AddAddressSheet(),
    );
    if (added == true && mounted) setState(() {});
  }

  Future<void> _delete(SavedAddress address) async {
    final yes = await confirmDialog(context, title: 'Delete this address?', body: address.fullAddress, action: 'Delete', destructive: true);
    if (yes && mounted) setState(() => AddressService.remove(address.id));
  }

  @override
  Widget build(BuildContext context) {
    final addresses = AddressService.all();
    return Scaffold(
      appBar: AppBar(title: const Text('Saved addresses')),
      floatingActionButton: addresses.isEmpty
          ? null
          : FloatingActionButton.extended(onPressed: _add, icon: const Icon(Icons.add), label: const Text('Add address')),
      body: addresses.isEmpty
          ? EmptyState(
              icon: Icons.location_on_outlined,
              title: 'No saved addresses',
              message: 'Save the places you book for.',
              action: ElevatedButton(onPressed: _add, child: const Text('Add address')),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 96),
              itemCount: addresses.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (_, i) => _AddressCard(
                address: addresses[i],
                onSetDefault: () => setState(() => AddressService.setDefault(addresses[i].id)),
                onDelete: () => _delete(addresses[i]),
              ),
            ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final SavedAddress address;
  final VoidCallback onSetDefault;
  final VoidCallback onDelete;

  const _AddressCard({required this.address, required this.onSetDefault, required this.onDelete});

  static IconData _icon(String label) => switch (label.toLowerCase()) {
    'home' => Icons.home_outlined,
    'work' => Icons.work_outline,
    _ => Icons.location_on_outlined,
  };

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.xs, AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconPlate(_icon(address.label)),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(address.label, style: AppText.title),
                    if (address.isDefault) const AppTag('Default'),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(address.fullAddress, style: AppText.bodyMuted),
              ],
            ),
          ),
          PopupMenuButton<VoidCallback>(
            tooltip: 'Options for ${address.label}',
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              if (!address.isDefault) PopupMenuItem(value: onSetDefault, child: const Text('Make default')),
              PopupMenuItem(value: onDelete, child: const Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddAddressSheet extends StatefulWidget {
  const _AddAddressSheet();

  @override
  State<_AddAddressSheet> createState() => _AddAddressSheetState();
}

class _AddAddressSheetState extends State<_AddAddressSheet> {
  final _formKey = GlobalKey<FormState>();
  String _label = 'Home';
  final _line1 = TextEditingController();
  final _area = TextEditingController();
  final _city = TextEditingController();
  final _pincode = TextEditingController();

  @override
  void dispose() {
    _line1.dispose();
    _area.dispose();
    _city.dispose();
    _pincode.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    AddressService.add(label: _label, line1: _line1.text.trim(), area: _area.text.trim(), city: _city.text.trim(), pincode: _pincode.text);
    Navigator.pop(context, true);
  }

  static String? _required(String? v) => (v ?? '').trim().isEmpty ? 'Fill this in' : null;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Add address', style: AppText.h2),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    for (final label in const ['Home', 'Work', 'Other'])
                      ChoiceChip(label: Text(label), selected: _label == label, onSelected: (_) => setState(() => _label = label)),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                _field(_line1, 'Flat, house or street', hint: AutofillHints.streetAddressLine1),
                _field(_area, 'Area'),
                _field(_city, 'City', hint: AutofillHints.addressCity),
                _field(
                  _pincode,
                  'Pincode',
                  hint: AutofillHints.postalCode,
                  keyboard: TextInputType.number,
                  formatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                  validator: (v) => RegExp(r'^[1-9]\d{5}$').hasMatch(v ?? '') ? null : 'Enter the 6-digit pincode',
                  last: true,
                ),
                const SizedBox(height: AppSpacing.sm),
                ElevatedButton(onPressed: _save, child: const Text('Save address')),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    String? hint,
    TextInputType? keyboard,
    List<TextInputFormatter>? formatters,
    String? Function(String?)? validator,
    bool last = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        inputFormatters: formatters,
        autofillHints: hint == null ? null : [hint],
        textCapitalization: TextCapitalization.words,
        textInputAction: last ? TextInputAction.done : TextInputAction.next,
        onFieldSubmitted: last ? (_) => _save() : null,
        decoration: InputDecoration(labelText: label),
        validator: validator ?? _required,
      ),
    );
  }
}
