import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import '../widgets/app_card.dart';
import '../widgets/app_feedback.dart';
import '../widgets/menu/content_section_view.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const _faqs = <(String, String)>[
    ('How do I book a service?', 'Pick a service from Home or Search, choose a package, then a time. Pay online, or in cash after the visit.'),
    ('Can I move or cancel a booking?', 'Not in the app yet. Call or message us with your order number and we will change it for you.'),
    ('When do I pay?', 'Online payments are taken when you book. Cash is paid to the professional after the work is done.'),
    ('Who comes to my home?', 'A professional who has passed a background check and is rated by customers after every visit.'),
  ];

  static const _contacts = <(IconData, String, String)>[
    (Icons.call_outlined, 'Phone', '+91 80 4718 0000'),
    (Icons.mail_outline, 'Email', 'support@quickserve.app'),
    (Icons.chat_outlined, 'WhatsApp', '+91 98800 12345'),
  ];

  Future<void> _copy(BuildContext context, String label, String value) async {
    final text = value.contains('@') ? value : value.replaceAll(' ', '');
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) showMessage(context, '$label copied');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text('Common questions', style: AppText.h2),
          const SizedBox(height: AppSpacing.md),
          const FaqList(_faqs),
          const SizedBox(height: AppSpacing.xxl),
          Text('Contact us', style: AppText.h2),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final (i, (icon, label, value)) in _contacts.indexed) ...[
                  if (i > 0) const Divider(),
                  ListTile(
                    leading: Icon(icon),
                    title: Text(value),
                    subtitle: Text(label),
                    trailing: const Icon(Icons.copy, size: 20, color: AppColors.muted, semanticLabel: 'Copy'),
                    onTap: () => _copy(context, label, value),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
