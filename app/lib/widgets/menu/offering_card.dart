import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../models/menu_models.dart';

class OfferingCard extends StatelessWidget {
  final MenuOffering offering;
  final VoidCallback onAdd;
  final VoidCallback onViewDetails;

  const OfferingCard({
    super.key,
    required this.offering,
    required this.onAdd,
    required this.onViewDetails,
  });

  @override
  Widget build(BuildContext context) {
    final startingPrice =
    offering.extras.isNotEmpty
        ? offering.extras.first.price
        : 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                offering.imageUrl,
                width: 110,
                height: 110,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    offering.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    offering.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        size: 16,
                        color: Colors.amber,
                      ),
                      const SizedBox(width: 4),
                      Text('${offering.rating}'),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          offering.bookingLabel,
                          overflow:
                          TextOverflow.ellipsis,
                          style: TextStyle(
                            color:
                            Colors.grey.shade600,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Text('Starts at ', style: AppText.caption),
                      Text(
                        '₹$startingPrice',
                        style: AppText.mono(15,
                            w: FontWeight.w600, color: AppColors.pine700),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: onAdd,
                          child: const Text(
                            'Add',
                          ),
                        ),
                      ),

                      const SizedBox(width: 8),

                      Expanded(
                        child: OutlinedButton(
                          onPressed: onViewDetails,
                          child: const Text(
                            'View Details',
                          ),
                        ),
                      ),
                    ],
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