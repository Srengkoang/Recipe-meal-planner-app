import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SelectRecipeScreen extends StatelessWidget {
  final userId = FirebaseAuth.instance.currentUser!.uid;

  SelectRecipeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Select Recipe')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('recipes')
            .where('userId', isEqualTo: userId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final recipes = snapshot.data!.docs;
          if (recipes.isEmpty) {
            return const Center(child: Text('No recipes available.'));
          }
          return ListView.builder(
            itemCount: recipes.length,
            itemBuilder: (context, index) {
              final recipe = recipes[index];
              return ListTile(
                title: Text(recipe['title']),
                subtitle: Text(recipe['ingredients']),
                onTap: () {
                  // Return both ID and title to MealPlannerScreen
                  Navigator.pop(context, {
                    'id': recipe.id,
                    'title': recipe['title'],
                  });
                },
              );
            },
          );
        },
      ),
    );
  }
}
