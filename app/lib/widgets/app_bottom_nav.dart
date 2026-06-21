import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Bottom navigation bar matching the QuickServe design (warm-white, top
/// hairline, pine-active). Only "Home" is wired today; the rest surface a
/// "coming soon" snackbar — mirroring the prototype's behaviour.
class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  const AppBottomNav({super.key, this.currentIndex = 0});

  static const _items = <(IconData, String)>[
    (Icons.home_rounded, 'Home'),
    (Icons.calendar_today_rounded, 'Bookings'),
    (Icons.search_rounded, 'Search'),
    (Icons.local_offer_rounded, 'Offers'),
    (Icons.person_rounded, 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.warmWhite,
        border: Border(top: BorderSide(color: AppColors.stone)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: List.generate(_items.length, (i) {
              final (icon, label) = _items[i];
              final active = i == currentIndex;
              return Expanded(
                child: InkWell(
                  onTap: () {
                    if (i == currentIndex) return;
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(content: Text('$label — coming soon')),
                      );
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon,
                          size: 23,
                          color: active ? AppColors.pine600 : AppColors.slate),
                      const SizedBox(height: 4),
                      Text(
                        label,
                        style: AppText.caption.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: active ? AppColors.pine600 : AppColors.slate,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
