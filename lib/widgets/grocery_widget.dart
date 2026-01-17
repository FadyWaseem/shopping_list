import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shopping_list/data/categories.dart';
// import 'package:shopping_list/data/dummy_items.dart';
import 'package:shopping_list/models/grocery_item.dart';
import 'package:shopping_list/widgets/new_item.dart';
import 'package:http/http.dart' as http; // as  to create an alias object = http

class GroceryWidget extends StatefulWidget {
  const GroceryWidget({super.key});

  @override
  State<GroceryWidget> createState() => _GroceryWidgetState();
}

class _GroceryWidgetState extends State<GroceryWidget> {
  List<GroceryItem> _groceryItems = [];
  // var _isLoading = true;
  late Future<List<GroceryItem>> _loadedItems;
  // String? _error; // Variable to hold error message

  @override // Initialize state and load items from the server
  void initState() {
    super.initState();
    _loadedItems = _loadItems(); // Initialize _loadedItems
  }

  Future<List<GroceryItem>> _loadItems() async {
    final url = Uri.https(
      'shopping-list-1323f-default-rtdb.firebaseio.com',
      'shopping-list.json', // Endpoint for storing grocery items
    );
    // try {
    final response = await http.get(url);
    if (response.statusCode >= 400) {
      // setState(() {
      //   _error = 'Failed to load items. Please try again later.';
      // });
      // return ;
      throw Exception('Failed to load items. Please try again later.');
    }
    if (response.body == 'null') {
      // setState(() {
      //   _isLoading = false;
      // });
      return [];
    }
    final Map<String, dynamic> listData = json.decode(response.body);
    final List<GroceryItem> loadedItems =
        []; // didn't use _ because the function is local
    for (final item in listData.entries) {
      final category = categories.entries
          .firstWhere(
            //match only one item and out (the first item that matches)
            (catItem) => catItem.value.title == item.value['category'],
          )
          .value; // Find category by title
      loadedItems.add(
        GroceryItem(
          id: item.key,
          name: item.value['name'],
          quantity: item.value['quantity'],
          category: category,
        ),
      );
    }
    return loadedItems;
    // setState(() {
    //   _groceryItems = loadedItems;
    //   _isLoading = false;
    // });
    // } catch (error) {
    // setState(() {
    //   _error = 'An error occurred. Please try again later.';
    // });
    // }
  }

  Future<void> _addItem() async {
    final newItem = await Navigator.of(
      context,
    ).push<GroceryItem>(MaterialPageRoute(builder: (ctx) => const NewItem()));
    if (newItem == null) {
      return;
    }
    setState(() {
      _groceryItems.add(newItem); // Add the new item to the list
    });
    // _loadItems(); // Reload items from the server after adding a new item
  }

  void _removeItem(GroceryItem item) async {
    final index = _groceryItems.indexOf(item);
    setState(() {
      _groceryItems.remove(item);
    });
    final url = Uri.https(
      'shopping-list-1323f-default-rtdb.firebaseio.com',
      'shopping-list/${item.id}.json', // Endpoint for deleting grocery items
    );
    final response = await http.delete(url);
    if (response.statusCode >= 400) {
      setState(() {
        // _error = 'Failed to delete item. Please try again later.';
        _groceryItems.insert(
          index,
          item,
        ); // Re-add the item if deletion fails with the same index
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Widget content = const Center(child: Text('No items added yet.'));
    // if (_isLoading) {
    //   content = const Center(child: CircularProgressIndicator());
    // }
    // else if (_groceryItems.isNotEmpty) {
    //   content = ListView.builder(
    //     itemCount: _groceryItems.length,
    //     itemBuilder: (context, index) {
    //       return Dismissible(
    //         onDismissed: (direction) {
    //           setState(() {
    //             _removeItem(_groceryItems[index]);
    //           });
    //         },
    //         key: ValueKey(_groceryItems[index].id),
    //         child: ListTile(
    //           title: Text(_groceryItems[index].name),
    //           leading: Container(
    //             width: 24,
    //             height: 24,
    //             color: _groceryItems[index].category.color,
    //           ),
    //           trailing: Text(_groceryItems[index].quantity.toString()),
    //         ),
    //       );
    //     },
    //   );
    // }
    // if (_error != null) {
    //   content = Center(child: Text(_error!));
    // }
    return Scaffold(
      appBar: AppBar(
        title: const Text('your Groceries'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              _addItem();
            },
          ),
        ],
      ),
      body: FutureBuilder(
        //not useful cuz the widget builder is not build the ui when the future is complete
        // future: _loadItems(), dont use it cuz it will be called every time the widget is built (set state)
        future: _loadedItems,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // waiting for the future to complete
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }
          if (snapshot.data!.isEmpty) {
            const Center(child: Text('No items added yet.'));
          }
          return ListView.builder(
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              return Dismissible(
                onDismissed: (direction) {
                  setState(() {
                    _removeItem(snapshot.data![index]);
                  });
                },
                key: ValueKey(snapshot.data![index].id),
                child: ListTile(
                  title: Text(snapshot.data![index].name),
                  leading: Container(
                    width: 24,
                    height: 24,
                    color: snapshot.data![index].category.color,
                  ),
                  trailing: Text(snapshot.data![index].quantity.toString()),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
