import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/menu_models.dart';

class AddToCartSheet extends StatefulWidget {
  final List<ExtraOption> extras;

  const AddToCartSheet({
    super.key,
    required this.extras,
  });

  @override
  State<AddToCartSheet> createState() =>
      _AddToCartSheetState();
}

class _AddToCartSheetState
    extends State<AddToCartSheet> {
  ExtraOption? selected;

  @override
  void initState() {
    super.initState();
    selected = widget.extras.first;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.stone,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Select package', style: AppText.h2),
            ),
            const SizedBox(height: AppSpacing.md),
            RadioGroup<ExtraOption>(
              groupValue: selected,
              onChanged: (value) => setState(() => selected = value),
              child: Column(
                children: widget.extras.map((extra) {
                  final isSel = selected == extra;
                  return Container(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    decoration: BoxDecoration(
                      color: isSel ? AppColors.pine50 : AppColors.surface,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                          color:
                              isSel ? AppColors.pine400 : AppColors.stone),
                    ),
                    child: RadioListTile<ExtraOption>(
                      value: extra,
                      activeColor: AppColors.pine500,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm),
                      title: Text(extra.label, style: AppText.title),
                      subtitle:
                          Text('${extra.duration} mins', style: AppText.caption),
                      secondary: Text('₹${extra.price}',
                          style: AppText.mono(15, w: FontWeight.w600)),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context, selected),
                child: const Text('Add to cart'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}