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

/// Home, Bookings and Account, each an icon beside its name.
class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  const AppBottomNav({super.key, this.currentIndex = 0});

  static const _items = <(IconData, IconData, String, String)>[
    (Icons.home_outlined, Icons.home, 'Home', '/home'),
    (Icons.calendar_today_outlined, Icons.calendar_today, 'Bookings', '/bookings'),
    (Icons.person_outline, Icons.person, 'Account', '/profile'),
  ];

  void _open(BuildContext context, int i) {
    if (i == currentIndex) return;
    final shell = ShellScope.maybeOf(context);
    if (shell != null) {
      shell.onSelect(i);
    } else {
      Navigator.pushReplacementNamed(context, _items[i].$4);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const Border(top: BorderSide(color: AppColors.line)),
      child: SafeArea(
        top: false,
        // Three names share the width, so they stop growing before they collide.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: SizedBox(
            height: 56,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, (icon, current, label, _)) in _items.indexed)
                  Expanded(
                    child: Semantics(
                      selected: i == currentIndex,
                      button: true,
                      child: InkWell(
                        onTap: () => _open(context, i),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(i == currentIndex ? current : icon, size: 21, color: i == currentIndex ? AppColors.petrol : AppColors.inkSoft),
                            const SizedBox(width: AppSpacing.sm - 2),
                            Flexible(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  label,
                                  style: i == currentIndex
                                      ? AppText.button.copyWith(fontSize: 16, color: AppColors.petrol)
                                      : AppText.title.copyWith(fontSize: 16, color: AppColors.inkSoft),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
