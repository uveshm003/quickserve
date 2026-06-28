import 'package:flutter/material.dart';

import '../core/network/api_exception.dart';
import '../core/theme/app_theme.dart';
import '../models/profile_models.dart';
import '../services/auth_service.dart';
import '../services/profile_api_service.dart';
import '../widgets/app_bottom_nav.dart';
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
  bool _loading = true;
  String? _error;
  UserProfile? _profile;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final profile = await ProfileApiService.fetchProfile();
      if (!mounted) return;
      setState(() {
        _profile = profile;
        _loading = false;
      });
    } on SessionExpiredException {
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (r) => false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e is ApiException ? e.message : e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to sign in again to book services.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Log out',
                style: AppText.title.copyWith(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    await AuthService.clearTokens();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      bottomNavigationBar: const AppBottomNav(currentIndex: 4),
      body: _loading
          ? const AppLoader()
          : _error != null
              ? AppErrorView(message: _error!, onRetry: _load)
              : _buildContent(_profile!),
    );
  }

  Widget _buildContent(UserProfile p) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        _header(p),
        const SizedBox(height: AppSpacing.xl),
        _infoCard(p),
        const SizedBox(height: AppSpacing.xl),
        _ActionTile(
          icon: Icons.calendar_today_rounded,
          label: 'My Bookings',
          // Inside the shell, switch to the Bookings tab (keeps tab state);
          // standalone, push the route.
          onTap: () {
            final shell = ShellScope.maybeOf(context);
            if (shell != null) {
              shell.onSelect(1);
            } else {
              Navigator.pushNamed(context, '/bookings');
            }
          },
        ),
        _ActionTile(
          icon: Icons.location_on_rounded,
          label: 'Saved Addresses',
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const SavedAddressesScreen())),
        ),
        _ActionTile(
          icon: Icons.payment_rounded,
          label: 'Payment Methods',
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const PaymentMethodsScreen())),
        ),
        _ActionTile(
          icon: Icons.help_outline_rounded,
          label: 'Help & Support',
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const HelpSupportScreen())),
        ),
        const SizedBox(height: AppSpacing.xl),
        OutlinedButton.icon(
          onPressed: _logout,
          icon: const Icon(Icons.logout_rounded, color: AppColors.danger),
          label: Text('Log out',
              style: AppText.button.copyWith(color: AppColors.danger)),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.danger,
            side: const BorderSide(color: AppColors.danger, width: 1.5),
          ),
        ),
      ],
    );
  }

  Widget _header(UserProfile p) {
    return Row(
      children: [
        Container(
          width: 64,
          height: 64,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.pine50,
            shape: BoxShape.circle,
          ),
          child: Text(p.initials,
              style: AppText.h2.copyWith(color: AppColors.pine600)),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(p.name.isEmpty ? 'QuickServe user' : p.name,
                  style: AppText.h1),
              const SizedBox(height: AppSpacing.xs),
              Row(
                children: [
                  Flexible(
                    child: Text(p.mobileNumber,
                        style: AppText.bodyMuted,
                        overflow: TextOverflow.ellipsis),
                  ),
                  if (p.mobileVerified) ...[
                    const SizedBox(width: AppSpacing.sm),
                    const Icon(Icons.verified_rounded,
                        size: 16, color: AppColors.pine500),
                  ],
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _infoCard(UserProfile p) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.warmWhite,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.stone),
      ),
      child: Column(
        children: [
          _infoRow(Icons.email_outlined, 'Email',
              p.email.isEmpty ? 'Not added' : p.email),
          const Divider(height: 1),
          _infoRow(Icons.event_available_outlined, 'Member since',
              _formatMemberSince(p.memberSince)),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.slate),
          const SizedBox(width: AppSpacing.md),
          Text(label, style: AppText.bodyMuted),
          const SizedBox(width: AppSpacing.lg),
          // Expanded (not Spacer + Flexible): give the value ALL remaining
          // width so a normal email shows in full instead of ellipsizing.
          Expanded(
            child: Text(value,
                textAlign: TextAlign.right,
                style: AppText.body,
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }

  /// "2025-01-12" -> "Jan 2025"; returns "—" if unparseable/empty.
  String _formatMemberSince(String iso) {
    final d = DateTime.tryParse(iso);
    if (d == null) return '—';
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[d.month - 1]} ${d.year}';
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      leading: Icon(icon, color: AppColors.pine600),
      title: Text(label, style: AppText.title),
      trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.slate),
      onTap: onTap,
    );
  }
}
