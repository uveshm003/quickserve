import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import '../models/address_models.dart';
import '../services/address_service.dart';
import '../widgets/app_feedback.dart';
import '../widgets/app_sheet.dart';
import '../widgets/app_states.dart';
import '../widgets/panel.dart';

class SavedAddressesScreen extends StatefulWidget {
  const SavedAddressesScreen({super.key});

  @override
  State<SavedAddressesScreen> createState() => _SavedAddressesScreenState();
}

class _SavedAddressesScreenState extends State<SavedAddressesScreen> {
  Future<void> _add() async {
    final added = await showAppSheet<bool>(context, title: 'Add address', builder: (_) => const _AddAddressSheet());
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
      body: addresses.isEmpty
          ? EmptyState(
              title: 'No saved addresses',
              message: 'Save the places you book for.',
              action: FilledButton(onPressed: _add, child: const Text('Add address')),
            )
          : PanelList(
              children: [
                Panel.rows(
                  child: LinedRows(
                    children: [
                      for (final address in addresses)
                        _AddressRow(
                          address: address,
                          onSetDefault: () => setState(() => AddressService.setDefault(address.id)),
                          onDelete: () => _delete(address),
                        ),
                    ],
                  ),
                ),
                Panel(
                  child: FilledButton.tonal(onPressed: _add, child: const Text('Add address')),
                ),
              ],
            ),
    );
  }
}

class _AddressRow extends StatelessWidget {
  final SavedAddress address;
  final VoidCallback onSetDefault;
  final VoidCallback onDelete;

  const _AddressRow({required this.address, required this.onSetDefault, required this.onDelete});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.xs, AppSpacing.md),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: address.label),
                    if (address.isDefault) TextSpan(text: '  Default', style: AppText.caption),
                  ],
                ),
                style: AppText.title,
              ),
              Text(address.fullAddress, style: AppText.bodyMuted),
            ],
          ),
        ),
        PopupMenuButton<VoidCallback>(
          tooltip: 'Options for ${address.label}',
          iconColor: AppColors.petrol,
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
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.lg),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final label in const ['Home', 'Work', 'Other'])
                  Semantics(
                    selected: _label == label,
                    child: _label == label
                        ? FilledButton(onPressed: () {}, child: Text(label))
                        : FilledButton.tonal(onPressed: () => setState(() => _label = label), child: Text(label)),
                  ),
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
            FilledButton(onPressed: _save, child: const Text('Save address')),
          ],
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
