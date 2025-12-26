import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'select_recipe_screen.dart';
import 'shopping_list_screen.dart';

class MealPlannerScreen extends StatefulWidget {
  const MealPlannerScreen({super.key});

  @override
  State<MealPlannerScreen> createState() => _MealPlannerScreenState();
}

class _MealPlannerScreenState extends State<MealPlannerScreen> {
  late String userId;
  Map<String, Map<String, String>> mealPlan = {}; // day -> {id, title}
  bool loading = true;

  @override
  void initState() {
    super.initState();
    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      // Redirect to login if user not logged in
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.pushReplacementNamed(context, '/login');
      });
    } else {
      userId = currentUser.uid;
      _loadMealPlan();
    }
  }

  Future<void> _loadMealPlan() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('meal_plans')
          .doc(userId)
          .get();

      if (doc.exists) {
        final data = Map<String, dynamic>.from(doc.data()!);
        setState(() {
          mealPlan = data.map(
            (day, recipe) => MapEntry(day, Map<String, String>.from(recipe)),
          );
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to load meal plan')),
      );
    } finally {
      setState(() {
        loading = false;
      });
    }
  }

  void _selectRecipe(String day) async {
    final selectedRecipe = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => SelectRecipeScreen()),
    );

    if (selectedRecipe != null) {
      if (mealPlan.containsValue(selectedRecipe)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Recipe already used this week')),
        );
        return;
      }

      setState(() {
        mealPlan[day] = Map<String, String>.from(selectedRecipe);
      });

      await FirebaseFirestore.instance
          .collection('meal_plans')
          .doc(userId)
          .set({day: selectedRecipe}, SetOptions(merge: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];

    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Weekly Meal Planner'),
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context); // back
          },
          icon: Image.asset(
            'assets/download (13).png', // your back icon image
            width: 24,
            height: 24,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ShoppingListScreen(),
                ),
              );
            },
            icon: Image.asset(
              'assets/download (8).png',
              width: 24,
              height: 24,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: days.map((day) {
          final recipe = mealPlan[day];

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 6),
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              title: Text(day),
              subtitle: Text(
                recipe != null ? recipe['title']! : 'No recipe selected',
              ),
              trailing: Image.asset(
                'assets/download (8).png', // small arrow or icon image
                width: 20,
                height: 20,
              ),
              onTap: () => _selectRecipe(day),
            ),
          );
        }).toList(),
      ),
    );
  }
}


