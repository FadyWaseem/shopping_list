import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shopping_list/data/categories.dart';
import 'package:shopping_list/models/category.dart';
import 'package:shopping_list/models/grocery_item.dart';
import 'package:http/http.dart' as http;

class NewItem extends StatefulWidget {
  const NewItem({super.key});

  @override
  State<NewItem> createState() => _NewItemState();
}

class _NewItemState extends State<NewItem> {
  final _formKey =
      GlobalKey<
        FormState
      >(); // GlobalKey for managing form state and validation
  var _enteredName = '';
  var _enteredQuantity = 1;
  var _selectedCategory =
      categories[Categories.vegetables]!; // Default to the first category
  var _isSending = false;
  void _saveItem() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isSending = true;
      });
      _formKey.currentState!.save();
      final url = Uri.https(
        'shopping-list-1323f-default-rtdb.firebaseio.com',
        'shopping-list.json', // Endpoint for storing grocery items
      );
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
        }, // Specify JSON content type
        body: json.encode({
          'name': _enteredName,
          'quantity': _enteredQuantity,
          'category': _selectedCategory.title, // Store category title
        }), // Convert data to JSON format
      ); // Await the response from the server and we can use .then()

      final Map<String, dynamic> responseData = json.decode(response.body);

      if (!context.mounted) {
        // Check if the context is still mounted before navigating
        return;
      }

      Navigator.of(context).pop(
        GroceryItem(
          id: responseData['name'],
          name: _enteredName,
          quantity: _enteredQuantity,
          category: _selectedCategory,
        ),
        // GroceryItem(
        //   id: DateTime.now().toString(),
        //   name: _enteredName,
        //   quantity: _enteredQuantity,
        //   category: _selectedCategory,
        // ),
      );
    }

    // Form is valid, proceed with saving the item
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add a new Item')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                maxLength: 50,
                decoration: const InputDecoration(labelText: 'Item Name'),
                validator: (value) {
                  if (value == null ||
                      value.isEmpty ||
                      value.trim().length <= 1 ||
                      value.trim().length > 50) {
                    return 'Error';
                  }
                  return null;
                },
                onSaved: (value) {
                  _enteredName = value!;
                },
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextFormField(
                      decoration: const InputDecoration(labelText: 'Quantity'),
                      keyboardType: TextInputType.number,
                      initialValue: _enteredQuantity.toString(),
                      validator: (value) {
                        if (value == null ||
                            value.isEmpty ||
                            int.tryParse(value) == null ||
                            int.parse(value) <= 0) {
                          return 'Must be a valid positive number';
                        }
                        return null;
                      },
                      onSaved: (value) {
                        _enteredQuantity = int.parse(value!);
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField(
                      items: [
                        for (final category
                            in categories
                                .entries) //entries convert map to list & gives key-value pairs
                          DropdownMenuItem(
                            value: category.key,
                            child: Row(
                              children: [
                                Container(
                                  width: 16,
                                  height: 16,
                                  color: category.value.color,
                                ),
                                SizedBox(width: 6),
                                Text(category.value.title),
                              ],
                            ),
                          ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedCategory = value! as Category;
                        });
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _isSending
                        ? null // Disable button while sending
                        : () {
                            _formKey.currentState!.reset();
                            Navigator.of(context).pop();
                          },
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: _isSending
                        ? null
                        : _saveItem, // Disable button while sending
                    child: _isSending
                        ? SizedBox(
                            // Show loading indicator while sending
                            height: 16,
                            width: 16,
                            child: const CircularProgressIndicator(),
                          )
                        : const Text('Add Item'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
