import 'package:flutter/material.dart';
import '../models/home_responses.dart';
import 'service_card.dart';

class SectionRow extends StatelessWidget {
  final HomeSection section;

  const SectionRow({required this.section, super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Section header ────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
          child: Text(
            section.title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        if (section.subtitle.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: Text(
              section.subtitle,
              style: const TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ),

        // ── Horizontal scroll of service cards ────────────────────────────
        SizedBox(
          height: 210,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: section.offerings.length,
            itemBuilder: (ctx, i) => ServiceCard(offering: section.offerings[i]),
          ),
        ),
      ],
    );
  }
}
