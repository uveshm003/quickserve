import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/format_utils.dart';
import '../../models/menu_models.dart';
import '../app_card.dart';

/// Asks which package to add. Closes with the chosen [ExtraOption].
class AddToCartSheet extends StatefulWidget {
  final String name;
  final List<ExtraOption> extras;

  const AddToCartSheet({super.key, required this.name, required this.extras});

  @override
  State<AddToCartSheet> createState() => _AddToCartSheetState();
}

class _AddToCartSheetState extends State<AddToCartSheet> {
  late ExtraOption? _selected = widget.extras.firstOrNull;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Choose a package', style: AppText.h2),
                Text(widget.name, style: AppText.bodyMuted),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: RadioGroup<ExtraOption>(
                groupValue: _selected,
                onChanged: (value) => setState(() => _selected = value),
                child: Column(
                  children: [
                    for (final extra in widget.extras)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: AppCard(
                          padding: EdgeInsets.zero,
                          selected: _selected == extra,
                          child: RadioListTile<ExtraOption>(
                            value: extra,
                            contentPadding: const EdgeInsets.fromLTRB(AppSpacing.sm, 0, AppSpacing.lg, 0),
                            title: Text(extra.label, style: AppText.title),
                            subtitle: extra.duration > 0 ? Text(formatMinutes(extra.duration), style: AppText.caption) : null,
                            secondary: Text(formatCurrency(extra.price), style: AppText.figures(17)),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ElevatedButton(onPressed: _selected == null ? null : () => Navigator.pop(context, _selected), child: const Text('Add to cart')),
          ),
        ],
      ),
    );
  }
}
