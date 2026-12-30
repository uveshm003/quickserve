import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// "Add", which turns into − 1 + in the same place once there is one.
class QuantityControl extends StatelessWidget {
  final int quantity;

  /// What is being counted, for people who cannot see the row.
  final String name;
  final ValueChanged<int> onChange;

  const QuantityControl({super.key, required this.quantity, required this.name, required this.onChange});

  static const double _width = 116;
  static const double _height = 44;

  @override
  Widget build(BuildContext context) {
    if (quantity == 0) {
      return Semantics(
        label: 'Add $name',
        excludeSemantics: true,
        button: true,
        onTap: () => onChange(1),
        child: FilledButton.tonal(
          style: FilledButton.styleFrom(minimumSize: const Size(_width, _height)),
          onPressed: () => onChange(1),
          child: const Text('Add'),
        ),
      );
    }
    Widget step(IconData icon, String tooltip, int delta) => IconButton(
      tooltip: tooltip,
      onPressed: () => onChange(delta),
      icon: Icon(icon, size: 20, color: AppColors.surface),
      constraints: const BoxConstraints(minWidth: _height, minHeight: _height),
      padding: EdgeInsets.zero,
    );
    return Material(
      color: AppColors.petrol,
      borderRadius: AppRadius.controls,
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: _width, minHeight: _height),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            step(Icons.remove, 'One less $name', -1),
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 28),
              child: Text(
                '$quantity',
                textAlign: TextAlign.center,
                style: AppText.figures(18, color: AppColors.surface),
              ),
            ),
            step(Icons.add, 'One more $name', 1),
          ],
        ),
      ),
    );
  }
}
