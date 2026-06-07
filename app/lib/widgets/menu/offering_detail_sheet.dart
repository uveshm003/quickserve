import 'package:flutter/material.dart';

import '../../models/menu_models.dart';
import 'brands_section.dart';
import 'bullet_list_section.dart';
import 'exclusion_list_section.dart';
import 'faq_section.dart';
import 'icon_list_section.dart';
import 'steps_section.dart';
import 'technician_card_section.dart';

class OfferingDetailSheet extends StatelessWidget {
  final MenuOffering offering;

  const OfferingDetailSheet({
    super.key,
    required this.offering,
  });

  Widget _buildSection(ContentSection section) {
    switch (section.type) {
      case 'faq':
        return FaqSection(
          title: section.title,
          items: section.items,
        );

      case 'steps':
        return StepsSection(
          title: section.title,
          items: section.items,
        );

      case 'bullet_list':
        return BulletListSection(
          title: section.title,
          items: section.items,
        );

      case 'brands':
        return BrandsSection(
          title: section.title,
          items: section.items,
        );

      case 'technician_card':
        return TechnicianCardSection(
          title: section.title,
          items: section.items,
        );

      case 'icon_list':
        return IconListSection(
          title: section.title,
          items: section.items,
        );

      case 'exclusion_list':
        return ExclusionListSection(
          title: section.title,
          items: section.items,
        );

      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, controller) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(24),
            ),
          ),
          child: ListView(
            controller: controller,
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  offering.imageUrl,
                  height: 220,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

              const SizedBox(height: 16),

              Text(
                offering.name,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Row(
                children: [
                  const Icon(
                    Icons.star,
                    color: Colors.amber,
                    size: 18,
                  ),
                  const SizedBox(width: 4),
                  Text('${offering.rating}'),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      offering.bookingLabel,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Text(
                offering.description,
                style: TextStyle(
                  color: Colors.grey.shade700,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Packages',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              ...offering.extras.map(
                    (extra) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(extra.label),
                    subtitle: Text(
                      '${extra.duration} mins',
                    ),
                    trailing: Text(
                      '₹${extra.price}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Service Details',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              ...offering.offeringContent.sections.map(
                    (section) => _buildSection(section),
              ),

              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }
}