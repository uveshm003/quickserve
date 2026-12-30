import 'package:flutter/material.dart';

import '../widgets/app_bottom_nav.dart';
import 'bookings_screen.dart';
import 'home_screen.dart';
import 'offers_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

/// Persistent tab host. Keeps all five tabs alive in an [IndexedStack] so
/// switching tabs preserves each screen's state and scroll position and never
/// re-fetches. The per-screen [AppBottomNav] talks back through [ShellScope] to
/// change the active index instead of pushing a new route.
class HomeShell extends StatefulWidget {
  final int initialIndex;
  const HomeShell({super.key, this.initialIndex = 0});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _index = widget.initialIndex;

  void _select(int i) {
    if (i != _index) setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // On a non-Home tab, the system back gesture returns to Home instead of
      // exiting the app.
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _index != 0) _select(0);
      },
      child: ShellScope(
        onSelect: _select,
        child: IndexedStack(
          index: _index,
          // Each tab shows its own messages. A shared messenger would put a message on all five at
          // once, which breaks the next page transition.
          children: const [
            ScaffoldMessenger(child: HomeScreen()),
            ScaffoldMessenger(child: BookingsScreen()),
            ScaffoldMessenger(child: SearchScreen(autofocus: false)),
            ScaffoldMessenger(child: OffersScreen()),
            ScaffoldMessenger(child: ProfileScreen()),
          ],
        ),
      ),
    );
  }
}
