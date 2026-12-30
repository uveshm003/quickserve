import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/session.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/error_utils.dart';
import '../core/utils/format_utils.dart';
import '../models/profile_models.dart';
import '../services/profile_api_service.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_card.dart';
import '../widgets/app_states.dart';
import 'help_support_screen.dart';
import 'payment_methods_screen.dart';
import 'saved_addresses_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String? _error;
  UserProfile? _profile;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_error != null) setState(() => _error = null);
    try {
      final profile = await ProfileApiService.fetchProfile();
      if (mounted) setState(() => _profile = profile);
    } on SessionExpiredException {
      if (mounted) goToLogin(context);
    } catch (e) {
      if (mounted) setState(() => _error = friendlyMessage(e));
    }
  }

  void _openBookings() {
    final shell = ShellScope.maybeOf(context);
    if (shell != null) {
      shell.onSelect(1);
    } else {
      Navigator.pushNamed(context, '/bookings');
    }
  }

  void _open(Widget screen) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      bottomNavigationBar: const AppBottomNav(currentIndex: 4),
      body: profile == null && _error == null
          ? const AppLoader()
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                // Addresses, help and logging out still work when the profile does not load.
                if (profile != null)
                  _ProfileCard(profile)
                else
                  AppCard(
                    child: Row(
                      children: [
                        Expanded(child: Text('Your details did not load. ${_error!}', style: AppText.body)),
                        TextButton(onPressed: _load, child: const Text('Try again')),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.lg),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      _Row(icon: Icons.event_note_outlined, label: 'My bookings', onTap: _openBookings),
                      const Divider(),
                      _Row(icon: Icons.location_on_outlined, label: 'Saved addresses', onTap: () => _open(const SavedAddressesScreen())),
                      const Divider(),
                      _Row(icon: Icons.credit_card, label: 'Payment methods', onTap: () => _open(const PaymentMethodsScreen())),
                      const Divider(),
                      _Row(icon: Icons.help_outline, label: 'Help', onTap: () => _open(const HelpSupportScreen())),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                OutlinedButton(onPressed: () => confirmLogOut(context), child: const Text('Log out')),
              ],
            ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final UserProfile profile;
  const _ProfileCard(this.profile);

  @override
  Widget build(BuildContext context) {
    final since = DateTime.tryParse(profile.memberSince);
    return AppCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: AppColors.yellow, borderRadius: AppRadius.card),
            child: MediaQuery.withNoTextScaling(child: Text(profile.initials, style: AppText.h1)),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.name.isEmpty ? 'QuickServe user' : profile.name, style: AppText.h2),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(profile.mobileNumber, style: AppText.body),
                    if (profile.mobileVerified) const Icon(Icons.verified, size: 16, color: AppColors.success, semanticLabel: 'Verified'),
                  ],
                ),
                if (profile.email.isNotEmpty) Text(profile.email, style: AppText.body),
                if (since != null) Text('Member since ${formatMonth(since)}', style: AppText.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _Row({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon),
    title: Text(label),
    trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
    onTap: onTap,
  );
}
