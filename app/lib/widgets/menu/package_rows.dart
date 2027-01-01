import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/format_utils.dart';
import '../../models/menu_models.dart';
import '../../services/cart_state_service.dart';
import '../panel.dart';
import '../quantity_control.dart';

/// The packages of a service, each with its price and the way to add it.
class PackageRows extends StatelessWidget {
  final MenuOffering offering;
  final void Function(ExtraOption extra, int delta) onChange;
  const PackageRows({super.key, required this.offering, required this.onChange});

  @override
  Widget build(BuildContext context) {
    if (offering.extras.isEmpty) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
        child: Text('Not available right now', style: AppText.title),
      );
    }
    return ValueListenableBuilder(
      valueListenable: CartStateService.revision,
      builder: (context, _, _) => LinedRows(
        children: [
          for (final extra in offering.extras)
            _Package(
              extra: extra,
              control: QuantityControl(
                quantity: CartStateService.getQuantity(offering.id, extra.priceId),
                name: '${offering.name}, ${extra.label}',
                onChange: (delta) => onChange(extra, delta),
              ),
            ),
        ],
      ),
    );
  }
}

class _Package extends StatelessWidget {
  final ExtraOption extra;
  final Widget control;
  const _Package({required this.extra, required this.control});

  @override
  Widget build(BuildContext context) {
    final name = Text.rich(
      TextSpan(
        children: [
          TextSpan(text: extra.label),
          if (extra.duration > 0) TextSpan(text: '  ${formatMinutes(extra.duration)}', style: AppText.caption),
        ],
      ),
      style: AppText.title,
    );
    final price = Text(formatCurrency(extra.price), style: AppText.figures(18));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      child: LayoutBuilder(
        builder: (context, room) => AppLayout.isTight(context, room.maxWidth)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  name,
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(child: price),
                      control,
                    ],
                  ),
                ],
              )
            : Row(
                children: [
                  Expanded(child: name),
                  const SizedBox(width: AppSpacing.sm),
                  price,
                  const SizedBox(width: AppSpacing.md),
                  control,
                ],
              ),
      ),
    );
  }
}
