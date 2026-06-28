import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/address_models.dart';
import '../services/address_service.dart';

class SavedAddressesScreen extends StatefulWidget {
  const SavedAddressesScreen({super.key});

  @override
  State<SavedAddressesScreen> createState() => _SavedAddressesScreenState();
}

class _SavedAddressesScreenState extends State<SavedAddressesScreen> {
  List<SavedAddress> get _addresses => AddressService.all();

  Future<void> _addAddress() async {
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _AddAddressSheet(),
    );
    if (added == true) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Addresses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addAddress,
        backgroundColor: AppColors.cta,
        foregroundColor: AppColors.onCta,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add address'),
      ),
      body: _addresses.isEmpty
          ? _empty()
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, 96),
              itemCount: _addresses.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
              itemBuilder: (_, i) => _AddressCard(
                address: _addresses[i],
                onSetDefault: () =>
                    setState(() => AddressService.setDefault(_addresses[i].id)),
                onDelete: () =>
                    setState(() => AddressService.remove(_addresses[i].id)),
              ),
            ),
    );
  }

  Widget _empty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_off_outlined,
                size: 44, color: AppColors.slate),
            const SizedBox(height: AppSpacing.md),
            Text('No saved addresses', style: AppText.h2),
            const SizedBox(height: AppSpacing.sm),
            Text('Add an address to book services faster.',
                textAlign: TextAlign.center, style: AppText.bodyMuted),
          ],
        ),
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  final SavedAddress address;
  final VoidCallback onSetDefault;
  final VoidCallback onDelete;

  const _AddressCard({
    required this.address,
    required this.onSetDefault,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
            color: address.isDefault ? AppColors.pine300 : AppColors.stone,
            width: address.isDefault ? 1.5 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_labelIcon(address.label),
                  size: 18, color: AppColors.pine600),
              const SizedBox(width: AppSpacing.sm),
              Text(address.label, style: AppText.title),
              if (address.isDefault) ...[
                const SizedBox(width: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.pine50,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text('Default',
                      style: AppText.caption.copyWith(
                          color: AppColors.pine700,
                          fontWeight: FontWeight.w700,
                          fontSize: 11)),
                ),
              ],
              const Spacer(),
              PopupMenuButton<String>(
                onSelected: (v) {
                  if (v == 'default') onSetDefault();
                  if (v == 'delete') onDelete();
                },
                itemBuilder: (_) => [
                  if (!address.isDefault)
                    const PopupMenuItem(
                        value: 'default', child: Text('Set as default')),
                  const PopupMenuItem(value: 'delete', child: Text('Delete')),
                ],
                icon: const Icon(Icons.more_vert_rounded,
                    color: AppColors.slate),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(address.fullAddress, style: AppText.bodyMuted),
        ],
      ),
    );
  }

  IconData _labelIcon(String label) {
    switch (label.toLowerCase()) {
      case 'home':
        return Icons.home_rounded;
      case 'work':
        return Icons.work_rounded;
      default:
        return Icons.location_on_rounded;
    }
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
    AddressService.add(
      label: _label,
      line1: _line1.text.trim(),
      area: _area.text.trim(),
      city: _city.text.trim(),
      pincode: _pincode.text.trim(),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.lg + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add address', style: AppText.h2),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              children: ['Home', 'Work', 'Other'].map((l) {
                final selected = _label == l;
                return ChoiceChip(
                  label: Text(l),
                  selected: selected,
                  onSelected: (_) => setState(() => _label = l),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),
            _field(_line1, 'Flat / House / Street'),
            _field(_area, 'Area / Locality'),
            Row(
              children: [
                Expanded(child: _field(_city, 'City')),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                    child: _field(_pincode, 'Pincode',
                        keyboard: TextInputType.number)),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton(onPressed: _save, child: const Text('Save address')),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label,
      {TextInputType? keyboard}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: TextFormField(
        controller: c,
        keyboardType: keyboard,
        decoration: InputDecoration(labelText: label),
        validator: (v) =>
            (v == null || v.trim().isEmpty) ? 'Required' : null,
      ),
    );
  }
}
