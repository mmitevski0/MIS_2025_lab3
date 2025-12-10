import 'package:flutter/material.dart';
import '../models/meal_model.dart';
import '../services/api_service.dart';

class MealDetailsScreen extends StatefulWidget {
  static const routeName = '/details';
  final int mealId;

  const MealDetailsScreen({
    super.key,
    required this.mealId,
  });

  @override
  State<MealDetailsScreen> createState() => _MealDetailsScreenState();
}

class _MealDetailsScreenState extends State<MealDetailsScreen> {
  final ApiService _apiService = ApiService();
  late Future<Meal> _mealDetailsFuture;

  @override
  void initState() {
    super.initState();
    if (widget.mealId == 0) {
      _mealDetailsFuture = _apiService.fetchRandomRecipe();
    } else {
      _mealDetailsFuture = _apiService.fetchRecipeDetails(widget.mealId);
    }
  }


  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.orange,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.mealId == 0 ? 'Random recipe' : 'Recipe details'),
        backgroundColor: Colors.orange.shade400,
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<Meal>(
        future: _mealDetailsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.orange));
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error while loading the recipe: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text('Recipe not found.'));
          }

          final meal = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.network(
                    meal.img,
                    fit: BoxFit.cover,
                    height: 250,
                    width: double.infinity,
                  ),
                ),
                const SizedBox(height: 15),

                Text(
                  meal.name,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.start,
                ),
                const Divider(color: Colors.grey),

                if (meal.ingredients != null && meal.ingredients!.isNotEmpty)
                  _buildSectionTitle('Ingredients'),

                if (meal.ingredients != null)
                  ...meal.ingredients!.map((ingredient) => Padding(
                    padding: const EdgeInsets.only(bottom: 4.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('• ', style: TextStyle(color: Colors.orange, fontSize: 18)),
                        Expanded(
                          child: Text(
                            ingredient,
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                  )).toList(),
                const Divider(),

                if (meal.instruction != null)
                  _buildSectionTitle('Instructions'),

                if (meal.instruction != null)
                  Text(
                    meal.instruction!,
                    style: const TextStyle(fontSize: 16, height: 1.5),
                  ),
                const SizedBox(height: 20),

                if (meal.youtube != null && meal.youtube!.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle('Video link'),
                      Text(
                        meal.youtube!,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.blue,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                      const SizedBox(height: 15),
                    ],
                  ),

                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }
}