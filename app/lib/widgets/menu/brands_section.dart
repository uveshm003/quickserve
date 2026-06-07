import 'package:flutter/material.dart';

class BrandsSection extends StatelessWidget {
  final String title;
  final List<dynamic> items;

  const BrandsSection({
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

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: items.map<Widget>((brand) {
                return Chip(
                  label: Text(
                    brand.toString(),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}