import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/item_model.dart';
import 'add_edit_item.dart';
import 'price_check_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Item> allItems = [];
  List<Item> filteredItems = [];

  String searchText = '';
  String selectedCategory = 'All';

  final List<String> categories = [
    'All',
    'Rice',
    'Oil',
    'Snacks',
    'Beverages',
    'Others',
  ];

  @override
  void initState() {
    super.initState();
    loadItems();
  }

  void loadItems() async {
  await DBHelper.instance.insertPrebuiltItemsIfNeeded();
  allItems = await DBHelper.instance.getItems();
  applyFilters();
  }


  void applyFilters() {
    filteredItems = allItems.where((item) {
      final matchesSearch = item.name
          .toLowerCase()
          .contains(searchText.toLowerCase());

      final matchesCategory =
          selectedCategory == 'All' || item.category == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Grocery Items'),
        actions: [
          IconButton(
            icon: const Icon(Icons.price_check),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PriceCheckScreen(filteredItems),
                ),
              );
            },
          )
        ],
      ),

      body: Column(
        children: [
          // 🔍 Search Bar
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search item (English / தமிழ்)',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                searchText = value;
                applyFilters();
              },
            ),
          ),

          // 📂 Category Filter
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: DropdownButtonFormField<String>(
              value: selectedCategory,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Category',
              ),
              items: categories.map((cat) {
                return DropdownMenuItem(
                  value: cat,
                  child: Text(cat),
                );
              }).toList(),
              onChanged: (value) {
                selectedCategory = value!;
                applyFilters();
              },
            ),
          ),

          const SizedBox(height: 8),

          // 📋 Item List
          Expanded(
            child: filteredItems.isEmpty
                ? const Center(child: Text('No items found'))
                : ListView.builder(
                    itemCount: filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = filteredItems[index];
                      return ListTile(
                        title: Text(
                          item.name, // Tamil supported here
                          style: const TextStyle(fontSize: 16),
                        ),
                        subtitle: Text(item.category),
                        trailing: Text(
                          '₹ ${item.price}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddEditItem(item: item),
                            ),
                          );
                          loadItems();
                        },
                      );
                    },
                  ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddEditItem()),
          );
          loadItems();
        },
      ),
    );
  }
}
