import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'whole_words.dart';

/// Opens a sheet from the bottom with a title and a way to close it. [builder] fills the rest.
Future<T?> showAppSheet<T>(BuildContext context, {required String title, required WidgetBuilder builder}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.sm, 0),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(header: true, child: WholeWords(title, style: AppText.h2)),
                ),
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
              ],
            ),
          ),
          Flexible(child: builder(context)),
        ],
      ),
    ),
  ),
);
