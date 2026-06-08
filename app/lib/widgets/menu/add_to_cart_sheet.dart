import 'package:flutter/material.dart';

import '../../models/menu_models.dart';

class AddToCartSheet extends StatefulWidget {
  final List<ExtraOption> extras;

  const AddToCartSheet({
    super.key,
    required this.extras,
  });

  @override
  State<AddToCartSheet> createState() =>
      _AddToCartSheetState();
}

class _AddToCartSheetState
    extends State<AddToCartSheet> {
  ExtraOption? selected;

  @override
  void initState() {
    super.initState();
    selected = widget.extras.first;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Select Package',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            ...widget.extras.map(
                  (extra) => RadioListTile<ExtraOption>(
                value: extra,
                groupValue: selected,
                title: Text(extra.label),
                subtitle: Text(
                  '${extra.duration} mins',
                ),
                secondary: Text(
                  '₹${extra.price}',
                ),
                onChanged: (value) {
                  setState(() {
                    selected = value;
                  });
                },
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(
                    context,
                    selected,
                  );
                },
                child: const Text(
                  'Add To Cart',
                ),
              ),
            ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}