import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/session.dart';
import '../core/theme/app_theme.dart';
import '../core/utils/error_utils.dart';
import '../core/utils/format_utils.dart';
import '../models/profile_models.dart';
import '../services/profile_api_service.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_states.dart';
import '../widgets/panel.dart';
import '../widgets/whole_words.dart';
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

  void _open(Widget screen) => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      bottomNavigationBar: const AppBottomNav(currentIndex: 2),
      body: profile == null && _error == null
          ? const RowsLoader(rows: 4)
          : PanelList(
              children: [
                // Addresses, help and logging out still work when the profile does not load.
                if (profile != null) _Person(profile) else ProblemPanel(message: 'Your details did not load. ${_error!}', onRetry: _load),
                Panel.rows(
                  child: LinedRows(
                    children: [
                      _Row(label: 'Offers', onTap: () => Navigator.pushNamed(context, '/offers')),
                      _Row(label: 'Saved addresses', onTap: () => _open(const SavedAddressesScreen())),
                      _Row(label: 'Payment methods', onTap: () => _open(const PaymentMethodsScreen())),
                      _Row(label: 'Help', onTap: () => _open(const HelpSupportScreen())),
                    ],
                  ),
                ),
                Panel.rows(
                  child: ListTile(
                    title: Text('Log out', style: AppText.title.copyWith(color: AppColors.danger)),
                    onTap: () => confirmLogOut(context),
                  ),
                ),
              ],
            ),
    );
  }
}

class _Person extends StatelessWidget {
  final UserProfile profile;
  const _Person(this.profile);

  @override
  Widget build(BuildContext context) {
    final since = DateTime.tryParse(profile.memberSince);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(profile.name.isEmpty ? 'QuickServe user' : profile.name, style: AppText.h1),
          const SizedBox(height: AppSpacing.xs),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: profile.mobileNumber),
                if (profile.mobileVerified)
                  TextSpan(
                    text: '  Verified',
                    style: AppText.label.copyWith(color: AppColors.success),
                  ),
              ],
            ),
            style: AppText.body,
          ),
          if (profile.email.isNotEmpty) WholeWords(profile.email, style: AppText.body),
          if (since != null) Text('Member since ${formatMonth(since)}', style: AppText.caption),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _Row({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => ListTile(title: Text(label), trailing: const Icon(Icons.chevron_right), onTap: onTap);
}
