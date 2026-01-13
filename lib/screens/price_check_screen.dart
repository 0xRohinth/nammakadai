import 'package:flutter/material.dart';
import '../models/item_model.dart';

class PriceCheckScreen extends StatelessWidget {
  final List<Item> items;
  const PriceCheckScreen(this.items, {super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Price Check')),
      body: ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              title: Text(
                item.name,
                style: const TextStyle(fontSize: 20),
              ),
              trailing: Text(
                '₹ ${item.price}',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
