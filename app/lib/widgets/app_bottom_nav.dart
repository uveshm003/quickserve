import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Provided by [HomeShell] so the bottom nav can switch the persistent
/// `IndexedStack` tab (preserving state, no re-fetch) instead of pushing a new
/// route. When absent (a screen shown standalone), the nav falls back to route
/// navigation.
class ShellScope extends InheritedWidget {
  final void Function(int index) onSelect;

  const ShellScope({super.key, required this.onSelect, required super.child});

  static ShellScope? maybeOf(BuildContext context) => context.dependOnInheritedWidgetOfExactType<ShellScope>();

  @override
  bool updateShouldNotify(ShellScope oldWidget) => false;
}

/// The five tabs. The current one sits on a yellow plate.
class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  const AppBottomNav({super.key, this.currentIndex = 0});

  static const _items = <(IconData, String, String)>[
    (Icons.home_outlined, 'Home', '/home'),
    (Icons.event_note_outlined, 'Bookings', '/bookings'),
    (Icons.search, 'Search', '/search'),
    (Icons.sell_outlined, 'Offers', '/offers'),
    (Icons.person_outline, 'Profile', '/profile'),
  ];

  void _open(BuildContext context, int i) {
    if (i == currentIndex) return;
    final shell = ShellScope.maybeOf(context);
    if (shell != null) {
      shell.onSelect(i);
    } else {
      Navigator.pushReplacementNamed(context, _items[i].$3);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const Border(top: BorderSide(color: AppColors.line)),
      child: SafeArea(
        top: false,
        // Five labels share the width, so they stop growing before they collide.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: Row(
            children: [
              for (final (i, (icon, label, _)) in _items.indexed)
                Expanded(
                  child: Semantics(
                    selected: i == currentIndex,
                    button: true,
                    child: InkWell(
                      onTap: () => _open(context, i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
                              decoration: BoxDecoration(
                                color: i == currentIndex ? AppColors.yellow : AppColors.surface,
                                borderRadius: AppRadius.card,
                              ),
                              child: Icon(icon, size: 24, color: i == currentIndex ? AppColors.ink : AppColors.muted),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.tag.copyWith(color: i == currentIndex ? AppColors.ink : AppColors.muted),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
