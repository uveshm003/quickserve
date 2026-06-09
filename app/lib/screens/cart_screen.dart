import 'package:flutter/material.dart';

import '../models/cart_models.dart';
import '../services/cart_api_service.dart';
import '../services/cart_state_service.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _loading = true;
  String? _error;
  CartSummary? _summary;

  @override
  void initState() {
    super.initState();
    _validateCart();
  }

  Future<void> _validateCart() async {
    try {
      setState(() {
        _loading = true;
      });

      final summary = await CartApiService.validateCart(
        CartStateService.items,
      );

      CartStateService.summary = summary;

      if (!mounted) return;

      setState(() {
        _summary = summary;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _increase(
      ValidatedCartItem item,
      ) async {
    CartStateService.increaseQuantity(
      item.offeringId,
      item.extraId,
    );

    await _validateCart();
  }

  Future<void> _decrease(
      ValidatedCartItem item,
      ) async {
    CartStateService.decreaseQuantity(
      item.offeringId,
      item.extraId,
    );

    if (CartStateService.items.isEmpty) {
      if (!mounted) return;
      Navigator.pop(context);
      return;
    }

    await _validateCart();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Cart'),
        ),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Text(_error!),
          ),
        ),
      );
    }

    final summary = _summary;

    if (summary == null) {
      return const Scaffold(
        body: Center(
          child: Text('Cart is empty'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cart'),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CheckoutScreen(
                  summary: summary,
                ),
              ),
            );
          },
          child: Text(
            'Pay ₹${summary.finalAmount}',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...summary.items.map(
                (item) => Card(
              margin: const EdgeInsets.only(
                bottom: 12,
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.offeringName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      item.offeringExtraLabel,
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        IconButton(
                          onPressed: () =>
                              _decrease(item),
                          icon: const Icon(
                            Icons.remove_circle_outline,
                          ),
                        ),

                        Text(
                          '${item.quantity}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),

                        IconButton(
                          onPressed: () =>
                              _increase(item),
                          icon: const Icon(
                            Icons.add_circle_outline,
                          ),
                        ),

                        const Spacer(),

                        Text(
                          '₹${item.finalPrice}',
                          style: const TextStyle(
                            fontWeight:
                            FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Text('Item Total'),
                      const Spacer(),
                      Text(
                        '₹${summary.itemTotal}',
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Row(
                    children: [
                      const Text('Tax'),
                      const Spacer(),
                      Text(
                        '₹${summary.totalTax}',
                      ),
                    ],
                  ),

                  const Divider(),

                  Row(
                    children: [
                      const Text(
                        'Final Amount',
                        style: TextStyle(
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '₹${summary.finalAmount}',
                        style: const TextStyle(
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}