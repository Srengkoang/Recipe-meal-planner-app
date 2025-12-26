import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AddEditRecipeScreen extends StatefulWidget {
  final String? recipeId;
  const AddEditRecipeScreen({super.key, this.recipeId});

  @override
  State<AddEditRecipeScreen> createState() => _AddEditRecipeScreenState();
}

class _AddEditRecipeScreenState extends State<AddEditRecipeScreen> {
  final titleController = TextEditingController();
  final ingredientsController = TextEditingController();
  final instructionsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.recipeId != null) {
      FirebaseFirestore.instance
          .collection('recipes')
          .doc(widget.recipeId)
          .get()
          .then((doc) {
        titleController.text = doc['title'];
        ingredientsController.text = doc['ingredients'];
        instructionsController.text = doc['instructions'];
      });
    }
  }

  void saveRecipe() {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final data = {
      'userId': userId,
      'title': titleController.text,
      'ingredients': ingredientsController.text,
      'instructions': instructionsController.text,
    };

    if (widget.recipeId == null) {
      FirebaseFirestore.instance.collection('recipes').add(data);
    } else {
      FirebaseFirestore.instance.collection('recipes').doc(widget.recipeId).update(data);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // Use your image as the back button
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Image.asset(
            'assets/download (13).png',
            width: 24,
            height: 24,
          ),
        ),
        title: Text(widget.recipeId == null ? 'Add Recipe' : 'Edit Recipe'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: ingredientsController,
              decoration: const InputDecoration(labelText: 'Ingredients'),
            ),
            TextField(
              controller: instructionsController,
              decoration: const InputDecoration(labelText: 'Instructions'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveRecipe,
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
