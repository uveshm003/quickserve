import 'package:flutter/material.dart';

class TechnicianCardSection extends StatelessWidget {
  final String title;
  final List<dynamic> items;

  const TechnicianCardSection({
    super.key,
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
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
            const SizedBox(height: 16),
            ...items.map(
                  (item) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.verified,
                  color: Colors.green,
                ),
                title: Text(item['label'] ?? ''),
              ),
            ),
          ],
        ),
      ),
    );
  }
}