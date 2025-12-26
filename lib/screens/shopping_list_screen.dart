import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  late String userId;
  bool loading = true;

  List<String> shoppingItems = [];
  Set<String> boughtItems = {};

  @override
  void initState() {
    super.initState();

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      Navigator.pop(context);
      return;
    }

    userId = user.uid;
    _generateShoppingList();
  }

  Future<void> _generateShoppingList() async {
    try {
      final mealPlanDoc = await FirebaseFirestore.instance
          .collection('meal_plans')
          .doc(userId)
          .get();

      if (!mealPlanDoc.exists) {
        setState(() => loading = false);
        return;
      }

      final mealPlan = Map<String, dynamic>.from(mealPlanDoc.data()!);

      // Get recipe titles used this week
      final recipeTitles = mealPlan.values
          .map((recipe) => recipe['title'])
          .where((title) => title != null)
          .toSet();

      List<String> items = [];

      for (final title in recipeTitles) {
        final recipeQuery = await FirebaseFirestore.instance
            .collection('recipes')
            .where('title', isEqualTo: title)
            .limit(1)
            .get();

        if (recipeQuery.docs.isNotEmpty) {
          final ingredients = recipeQuery.docs.first['ingredients']
              .toString()
              .split('\n')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty);

          items.addAll(ingredients);
        }
      }

      setState(() {
        shoppingItems = items;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load shopping list')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping List'),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : shoppingItems.isEmpty
              ? const Center(
                  child: Text(
                    'No shopping items yet 🛒\nPlan your meals first!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: shoppingItems.length,
                  itemBuilder: (context, index) {
                    final item = shoppingItems[index];
                    final isBought = boughtItems.contains(item);

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: CheckboxListTile(
                        title: Text(
                          item,
                          style: TextStyle(
                            decoration: isBought
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        value: isBought,
                        onChanged: (value) {
                          setState(() {
                            value == true
                                ? boughtItems.add(item)
                                : boughtItems.remove(item);
                          });
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
