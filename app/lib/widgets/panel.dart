import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'whole_words.dart';

/// The pages of the app are stacks of these: a white band across the screen, with the floor
/// showing between one and the next.
class Panel extends StatelessWidget {
  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;

  const Panel({super.key, required this.child, this.color = AppColors.surface, this.padding = const EdgeInsets.all(AppSpacing.lg)});

  /// For rows that bring their own side margins, so a press fills the whole width.
  const Panel.rows({super.key, required this.child, this.color = AppColors.surface}) : padding = const EdgeInsets.symmetric(vertical: AppSpacing.xs);

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    child: Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppLayout.contentWidth),
        child: SizedBox(
          width: double.infinity,
          child: Padding(padding: padding, child: child),
        ),
      ),
    ),
  );
}

/// The heading of a panel, with a note or a small action on the right.
class PanelTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const PanelTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
    child: LayoutBuilder(
      builder: (context, room) {
        final title = Semantics(header: true, child: WholeWords(text, style: AppText.h2));
        // As wide as the panel, so it starts at the left whatever it sits in.
        if (trailing == null) return SizedBox(width: double.infinity, child: title);
        return AppLayout.isTight(context, room.maxWidth)
            ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [title, trailing!])
            : Row(
                children: [
                  Expanded(child: title),
                  const SizedBox(width: AppSpacing.md),
                  _RightColumn(child: trailing!),
                ],
              );
      },
    ),
  );
}

/// As wide as it needs to be, but never more than leaves room for the name on its left.
class _RightColumn extends StatelessWidget {
  final Widget child;
  const _RightColumn({required this.child});

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width.clamp(0, AppLayout.contentWidth) * 0.56),
    child: child,
  );
}

/// Panels one under another, 8 apart, scrolling together.
class PanelList extends StatelessWidget {
  final List<Widget> children;

  /// Pull to refresh.
  final Future<void> Function()? onRefresh;

  const PanelList({super.key, required this.children, this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final list = ListView.separated(
      physics: onRefresh == null ? null : const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      itemCount: children.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (_, i) => children[i],
    );
    return onRefresh == null ? list : RefreshIndicator(onRefresh: onRefresh!, child: list);
  }
}

/// Rows with a line between them. The line starts where the text starts.
class LinedRows extends StatelessWidget {
  final List<Widget> children;
  const LinedRows({super.key, required this.children});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, child) in children.indexed) ...[if (i > 0) const Divider(indent: AppSpacing.lg, endIndent: AppSpacing.lg), child],
    ],
  );
}

/// A name on the left and its value on the right, as on a receipt.
class ValueRow extends StatelessWidget {
  final String label;
  final String value;
  final TextStyle? labelStyle;
  final TextStyle? valueStyle;
  const ValueRow(this.label, this.value, {super.key, this.labelStyle, this.valueStyle});

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md - 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: labelStyle ?? AppText.bodyMuted)),
          const SizedBox(width: AppSpacing.lg),
          _RightColumn(
            child: Text(value, textAlign: TextAlign.end, style: valueStyle ?? AppText.title),
          ),
        ],
      ),
    ),
  );
}
