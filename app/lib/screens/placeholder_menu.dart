import 'package:flutter/material.dart';

class PlaceholderMenuPage extends StatelessWidget {
  const PlaceholderMenuPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Receives arguments from any navigation call
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>? ??
            {};

    final name = args['name'] as String? ?? 'Menu';
    final id = args['id'] as String? ?? '-';

    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.construction_rounded,
                size: 72, color: Colors.orange),
            const SizedBox(height: 20),
            const Text(
              'Menu Page',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
            const SizedBox(height: 6),
            Text(
              'ID: $id',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 32),
            const Text(
              'Coming soon',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
