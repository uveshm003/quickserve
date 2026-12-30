import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import '../widgets/app_feedback.dart';
import '../widgets/menu/content_section_view.dart';
import '../widgets/panel.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const _faqs = <(String, String)>[
    ('How do I book a service?', 'Pick a service from Home or Search, choose a package, then a time. Pay online, or in cash after the visit.'),
    ('Can I move or cancel a booking?', 'Not in the app yet. Call or message us with your order number and we will change it for you.'),
    ('When do I pay?', 'Online payments are taken when you book. Cash is paid to the professional after the work is done.'),
    ('Who comes to my home?', 'A professional who has passed a background check and is rated by customers after every visit.'),
  ];

  static const _contacts = <(String, String)>[('Phone', '+91 80 4718 0000'), ('Email', 'support@quickserve.app'), ('WhatsApp', '+91 98800 12345')];

  Future<void> _copy(BuildContext context, String label, String value) async {
    final text = value.contains('@') ? value : value.replaceAll(' ', '');
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) showMessage(context, '$label copied');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help')),
      body: PanelList(
        children: [
          Panel.rows(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const PanelTitle('Contact us'),
                LinedRows(
                  children: [
                    for (final (label, value) in _contacts)
                      ListTile(
                        title: Text(value),
                        subtitle: Text(label),
                        trailing: Text('Copy', style: AppText.button.copyWith(fontSize: 16, color: AppColors.petrol)),
                        onTap: () => _copy(context, label, value),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const Panel.rows(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [PanelTitle('Common questions'), FaqList(_faqs)]),
          ),
        ],
      ),
    );
  }
}
