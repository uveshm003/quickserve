import 'package:flutter/material.dart';

class FaqSection extends StatelessWidget {
  final String title;
  final List<dynamic> items;

  const FaqSection({
    super.key,
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            ...items.map(
                  (faq) => ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(
                  faq['question'] ?? '',
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 16,
                      bottom: 12,
                    ),
                    child: Text(
                      faq['answer'] ?? '',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}