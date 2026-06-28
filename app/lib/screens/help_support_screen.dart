import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const _faqs = <(String, String)>[
    (
      'How do I book a service?',
      'Pick a service from the home screen or search, choose a slot at checkout, '
          'and pay online or with cash on delivery.'
    ),
    (
      'Can I reschedule or cancel a booking?',
      'Yes — open the booking from the Bookings tab. Free cancellation is '
          'available up to 2 hours before the scheduled time.'
    ),
    (
      'When am I charged?',
      'For online payments you pay when you place the order. For cash on '
          'delivery you pay the technician after the service.'
    ),
    (
      'Are the professionals verified?',
      'All professionals are background-verified and rated by customers after '
          'every job.'
    ),
  ];

  void _copy(BuildContext context, String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$label copied')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text('FAQs', style: AppText.h2),
          const SizedBox(height: AppSpacing.sm),
          Container(
            decoration: BoxDecoration(
              color: AppColors.warmWhite,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.stone),
            ),
            child: Column(
              children: [
                for (var i = 0; i < _faqs.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  Theme(
                    data: Theme.of(context)
                        .copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg),
                      childrenPadding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      title: Text(_faqs[i].$1, style: AppText.title),
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child:
                              Text(_faqs[i].$2, style: AppText.bodyMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Contact us', style: AppText.h2),
          const SizedBox(height: AppSpacing.sm),
          _ContactRow(
            icon: Icons.call_rounded,
            label: 'Phone',
            value: '+91 80 4718 0000',
            onTap: () => _copy(context, 'Phone number', '+918047180000'),
          ),
          _ContactRow(
            icon: Icons.email_rounded,
            label: 'Email',
            value: 'support@quickserve.app',
            onTap: () => _copy(context, 'Email', 'support@quickserve.app'),
          ),
          _ContactRow(
            icon: Icons.chat_rounded,
            label: 'WhatsApp',
            value: '+91 98800 12345',
            onTap: () => _copy(context, 'WhatsApp number', '+919880012345'),
          ),
          const SizedBox(height: AppSpacing.xl),
          Center(
            child: Text('QuickServe • v1.0.0',
                style: AppText.caption),
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _ContactRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
      leading: CircleAvatar(
        backgroundColor: AppColors.pine50,
        child: Icon(icon, color: AppColors.pine600, size: 20),
      ),
      title: Text(label, style: AppText.bodyMuted),
      subtitle: Text(value, style: AppText.title),
      trailing: const Icon(Icons.copy_rounded, size: 18, color: AppColors.slate),
      onTap: onTap,
    );
  }
}
