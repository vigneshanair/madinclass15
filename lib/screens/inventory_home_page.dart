import 'package:flutter/material.dart';
import '../models/item.dart';
import '../services/firestore_service.dart';
import 'add_edit_item_screen.dart';
import 'insights_screen.dart';

class InventoryHomePage extends StatefulWidget {
  const InventoryHomePage({super.key});

  @override
  State<InventoryHomePage> createState() => _InventoryHomePageState();
}

class _InventoryHomePageState extends State<InventoryHomePage> {
  final FirestoreService _service = FirestoreService();
  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'All';
  bool _lowStockOnly = false; // quantity <= 5

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Item> _applyFilters(List<Item> items) {
    final q = _searchController.text.trim().toLowerCase();

    return items.where((item) {
      if (q.isNotEmpty && !item.name.toLowerCase().contains(q)) {
        return false;
      }
      if (_selectedCategory != 'All' &&
          item.category.toLowerCase() != _selectedCategory.toLowerCase()) {
        return false;
      }
      if (_lowStockOnly && item.quantity > 5) {
        return false;
      }
      return true;
    }).toList();
  }

  List<String> _extractCategories(List<Item> items) {
    final set = <String>{};
    for (final i in items) {
      final c = i.category.trim();
      if (c.isNotEmpty) set.add(c);
    }
    final list = set.toList()..sort();
    return ['All', ...list];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFEEF2FF), Color(0xFFF9FAFB)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: StreamBuilder<List<Item>>(
            stream: _service.getItemsStream(),
            builder: (context, snapshot) {
              final loading =
                  snapshot.connectionState == ConnectionState.waiting;
              final error = snapshot.hasError;
              final allItems = snapshot.data ?? [];
              final categories = _extractCategories(allItems);
              final filtered = _applyFilters(allItems);

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top bar
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Inventory',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Insights',
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.white,
                          ),
                          icon: const Icon(Icons.analytics_outlined,
                              color: Color(0xFF4F46E5)),
                          onPressed: allItems.isEmpty
                              ? null
                              : () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          InsightsScreen(items: allItems),
                                    ),
                                  );
                                },
                        ),
                      ],
                    ),
                  ),

                  // Search & filters card
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Card(
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            TextField(
                              controller: _searchController,
                              decoration: const InputDecoration(
                                hintText: 'Search items by name',
                                prefixIcon: Icon(Icons.search),
                              ),
                              onChanged: (_) => setState(() {}),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: DropdownButtonFormField<String>(
                                    value: _selectedCategory,
                                    items: categories
                                        .map(
                                          (c) => DropdownMenuItem(
                                            value: c,
                                            child: Text(c),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (val) {
                                      if (val == null) return;
                                      setState(() => _selectedCategory = val);
                                    },
                                    decoration: const InputDecoration(
                                      labelText: 'Category',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    const Text(
                                      'Low stock',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Color(0xFF6B7280),
                                      ),
                                    ),
                                    Switch(
                                      value: _lowStockOnly,
                                      onChanged: (v) =>
                                          setState(() => _lowStockOnly = v),
                                      activeColor: const Color(0xFF4F46E5),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  // Content area
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: () {
                        if (loading) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (error) {
                          return const Center(
                            child: Text(
                              'Error loading items. Check your Firestore setup.',
                              textAlign: TextAlign.center,
                            ),
                          );
                        }
                        if (allItems.isEmpty) {
                          return const Center(
                            child: Text(
                              'No items yet.\nTap the + button to add your first item.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          );
                        }
                        if (filtered.isEmpty) {
                          return const Center(
                            child: Text(
                              'No items match your filters.',
                              style: TextStyle(
                                  fontSize: 13, color: Color(0xFF9CA3AF)),
                            ),
                          );
                        }

                        return ListView.builder(
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final item = filtered[index];
                            final lowStock = item.quantity <= 5;

                            return Card(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 6),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 8),
                                title: Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Text(
                                  'Qty: ${item.quantity}  •  '
                                  '₹${item.price.toStringAsFixed(2)}  •  '
                                  '${item.category}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                                trailing: Icon(
                                  lowStock
                                      ? Icons.warning_amber_rounded
                                      : Icons.check_circle_outline,
                                  color:
                                      lowStock ? Colors.orange : Colors.green,
                                  size: 20,
                                ),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          AddEditItemScreen(item: item),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        );
                      }(),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF4F46E5),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddEditItemScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Item'),
      ),
    );
  }
}
