import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'add_edit_recipe_screen.dart';
import 'meal_planner_screen.dart';

class RecipeListScreen extends StatelessWidget {
  const RecipeListScreen({super.key});

  // Show recipe details in a dialog
  void _showRecipeDetails(BuildContext context, Map<String, dynamic> data) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(data['title'] ?? 'Recipe'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image
                if (data['imageUrl'] != null && data['imageUrl'].toString().isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      data['imageUrl'],
                      width: double.infinity,
                      height: 150,
                      fit: BoxFit.cover,
                    ),
                  )
                else
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      'assets/Easy-Homemade-Kimichi-1-1200.jpg',
                      width: double.infinity,
                      height: 150,
                      fit: BoxFit.cover,
                    ),
                  ),
                const SizedBox(height: 12),

                // Ingredients
                const Text(
                  'Ingredients:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(data['ingredients'] ?? '- No ingredients listed -'),
                const SizedBox(height: 12),

                // Recipe instructions (Kimchi example)
                const Text(
                  'Instructions:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const Text(
                  'Dear food lover,\n\n'
                  'Today, I will teach you how to make homemade kimchi!\n\n'
                  'Step 1: Cut the cabbage lengthwise into quarters and soak it in a saltwater solution for 2 hours.\n'
                  'Step 2: Rinse the cabbage thoroughly and drain it.\n'
                  'Step 3: In a large bowl, mix garlic, ginger, sugar, and Korean red pepper flakes to create the kimchi paste.\n'
                  'Step 4: Add chopped green onions, carrots, and fish sauce (optional) into the paste.\n'
                  'Step 5: Spread the paste evenly between each leaf of the cabbage.\n'
                  'Step 6: Pack the cabbage into a jar or airtight container and leave it at room temperature for 1-2 days.\n'
                  'Step 7: Once fermented to your liking, store it in the fridge and enjoy your delicious homemade kimchi!\n\n'
                  'Bon appétit! 🥢',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  // Show profile information
  void _showProfile(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      // If not logged in
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Profile'),
          content: const Text('No user logged in.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    } else {
      // Display user info
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Profile Information'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('UID: ${user.uid}'),
              Text('Email: ${user.email ?? "Not provided"}'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser!.uid;
    final recipesRef = FirebaseFirestore.instance
        .collection('recipes')
        .where('userId', isEqualTo: userId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Recipes'),
        actions: [
          IconButton(
            icon: Image.asset('assets/download (10).png', width: 24, height: 24),
            onPressed: () async => await FirebaseAuth.instance.signOut(),
          ),
          IconButton(
            icon: Image.asset('assets/download (8).png', width: 24, height: 24),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MealPlannerScreen()),
              );
            },
          ),
          IconButton(
            icon: Image.asset('assets/download (12).png', width: 24, height: 24),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddEditRecipeScreen()),
              );
            },
          ),
          IconButton(
            icon: Image.asset('assets/download (11).png', width: 24, height: 24),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MealPlannerScreen()),
              );
            },
          ),
          // Profile icon
          IconButton(
            icon: Image.asset('assets/download (14).png', width: 24, height: 24),
            onPressed: () => _showProfile(context),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: recipesRef.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No recipes yet. Tap + to add one!'));
          }

          final recipes = snapshot.data!.docs;

          return ListView.builder(
            itemCount: recipes.length,
            itemBuilder: (context, index) {
              final recipeDoc = recipes[index];
              final data = recipeDoc.data() as Map<String, dynamic>;
              final title = data['title'] ?? '';
              final ingredients = data['ingredients'] ?? '';
              final imageUrl = data['imageUrl'];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  leading: imageUrl != null && imageUrl.toString().isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            imageUrl,
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          ),
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            'assets/Easy-Homemade-Kimichi-1-1200.jpg',
                            width: 50,
                            height: 50,
                            fit: BoxFit.cover,
                          ),
                        ),
                  title: Text(title),
                  subtitle: Text(ingredients),
                  onTap: () => _showRecipeDetails(context, data),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddEditRecipeScreen(recipeId: recipeDoc.id),
                            ),
                          );
                        },
                        child: Image.asset('assets/edit.png', width: 24, height: 24),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () {
                          FirebaseFirestore.instance.collection('recipes').doc(recipeDoc.id).delete();
                        },
                        child: Image.asset('assets/delete.png', width: 24, height: 24),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
