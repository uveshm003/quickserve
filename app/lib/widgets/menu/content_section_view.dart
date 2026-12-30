import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/json_utils.dart';
import '../../models/menu_models.dart';
import '../app_card.dart';

/// One titled block of a service's details. The server picks the layout with [ContentSection.type]:
/// `faq`, `steps`, `bullet_list`, `brands`, `technician_card`, `icon_list` or `exclusion_list`.
///
/// Items may be plain strings or objects. An unknown type, or a section with nothing to show, is
/// left out.
class ContentSectionView extends StatelessWidget {
  final ContentSection section;
  const ContentSectionView(this.section, {super.key});

  static String _text(Object? item) {
    if (item is! Map) return asString(item);
    final json = asJson(item);
    return ['label', 'title', 'question', 'text', 'name'].map((k) => asString(json[k])).firstWhere((t) => t.isNotEmpty, orElse: () => '');
  }

  @override
  Widget build(BuildContext context) {
    final items = section.items;
    if (items is! List) return const SizedBox.shrink();
    final usable = [
      for (final item in items)
        if (_text(item).isNotEmpty) item,
    ];
    if (usable.isEmpty) return const SizedBox.shrink();

    final body = switch (section.type) {
      'faq' => _faq(usable),
      'steps' => _steps(usable),
      'bullet_list' => _list(usable, null),
      'icon_list' => _list(usable, Icons.info_outline),
      'technician_card' => _list(usable, Icons.verified_outlined),
      'exclusion_list' => _list(usable, Icons.close, color: AppColors.danger),
      'brands' => Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [for (final item in usable) AppTag(_text(item), background: AppColors.fill)],
      ),
      _ => null,
    };
    if (body == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(section.title, style: AppText.h2),
          const SizedBox(height: AppSpacing.md),
          body,
          if (section.disclaimer.isNotEmpty) ...[const SizedBox(height: AppSpacing.sm), Text(section.disclaimer, style: AppText.caption)],
        ],
      ),
    );
  }

  Widget _list(List<dynamic> items, IconData? icon, {Color color = AppColors.ink}) => Column(
    children: [
      for (final item in items)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: SizedBox(
                  width: 28,
                  height: 20,
                  child: icon == null
                      ? const Align(
                          alignment: Alignment.centerLeft,
                          child: SizedBox.square(dimension: 6, child: ColoredBox(color: AppColors.ink)),
                        )
                      : Align(
                          alignment: Alignment.centerLeft,
                          child: Icon(icon, size: 20, color: color),
                        ),
                ),
              ),
              Expanded(child: Text(_text(item), style: AppText.body)),
            ],
          ),
        ),
    ],
  );

  Widget _steps(List<dynamic> items) => Column(
    children: [
      for (final (i, item) in items.indexed)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                margin: const EdgeInsets.only(right: AppSpacing.md),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: AppColors.yellow, borderRadius: BorderRadius.circular(AppRadius.sm)),
                child: Text(asString(item is Map ? item['step'] : null, '${i + 1}'), style: AppText.figures(15)),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_text(item), style: AppText.title),
                    if (item is Map && asString(item['description']).isNotEmpty) Text(asString(item['description']), style: AppText.bodyMuted),
                  ],
                ),
              ),
            ],
          ),
        ),
    ],
  );

  Widget _faq(List<dynamic> items) => FaqList([for (final item in items) (_text(item), asString(asJson(item)['answer']))]);
}

/// Questions that open to show their answers.
class FaqList extends StatelessWidget {
  final List<(String, String)> items;
  const FaqList(this.items, {super.key});

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        for (final (i, (question, answer)) in items.indexed) ...[
          if (i > 0) const Divider(),
          ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            childrenPadding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            title: Text(question, style: AppText.title),
            children: [Text(answer, style: AppText.bodyMuted)],
          ),
        ],
      ],
    ),
  );
}
