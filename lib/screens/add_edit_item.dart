import 'package:flutter/material.dart';
import '../models/item_model.dart';
import '../database/db_helper.dart';

class AddEditItem extends StatefulWidget {
  final Item? item;
  const AddEditItem({super.key, this.item});

  @override
  State<AddEditItem> createState() => _AddEditItemState();
}

class _AddEditItemState extends State<AddEditItem> {
  final _formKey = GlobalKey<FormState>();
  late String name, category;
  late double price;
  late int stock;

  @override
  void initState() {
    super.initState();
    name = widget.item?.name ?? '';
    category = widget.item?.category ?? '';
    price = widget.item?.price ?? 0;
    stock = widget.item?.stock ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.item == null ? 'Add Item' : 'Edit Item')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                initialValue: name,
                decoration: const InputDecoration(labelText: 'Item Name'),
                onSaved: (v) => name = v!,
              ),
              TextFormField(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Category'),
                onSaved: (v) => category = v!,
              ),
              TextFormField(
                initialValue: price.toString(),
                decoration: const InputDecoration(labelText: 'Price (₹)'),
                keyboardType: TextInputType.number,
                onSaved: (v) => price = double.parse(v!),
              ),
              TextFormField(
                initialValue: stock.toString(),
                decoration: const InputDecoration(labelText: 'Stock'),
                keyboardType: TextInputType.number,
                onSaved: (v) => stock = int.parse(v!),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                child: const Text('Save'),
                onPressed: () async {
                  _formKey.currentState!.save();
                  final newItem = Item(
                    id: widget.item?.id,
                    name: name,
                    category: category,
                    price: price,
                    stock: stock,
                  );

                  widget.item == null
                      ? await DBHelper.instance.insertItem(newItem)
                      : await DBHelper.instance.updateItem(newItem);

                  Navigator.pop(context);
                },
              )
            ],
          ),
        ),
      ),
    );
  }
}
