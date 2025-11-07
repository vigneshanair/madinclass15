import 'package:flutter/material.dart';
import '../models/item.dart';

class InsightsScreen extends StatelessWidget {
  final List<Item> items;

  const InsightsScreen({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final totalItems = items.length;
    final totalValue = items.fold<double>(
      0,
      (sum, item) => sum + (item.quantity * item.price),
    );
    final outOfStock =
        items.where((item) => item.quantity <= 0).toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory Insights'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF9FAFB), Color(0xFFEEF2FF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ListView(
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(Icons.list_alt),
                  title: const Text('Total unique items'),
                  trailing: Text(
                    '$totalItems',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.attach_money),
                  title: const Text('Total inventory value'),
                  trailing: Text(
                    totalValue.toStringAsFixed(2),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Out-of-stock items',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              if (outOfStock.isEmpty)
                const Text(
                  'No out-of-stock items 🎉',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.green,
                  ),
                )
              else
                ...outOfStock.map(
                  (item) => Card(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      dense: true,
                      title: Text(item.name),
                      subtitle: Text(item.category),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
