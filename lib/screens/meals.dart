import 'package:flutter/material.dart';
import '../models/meal_model.dart';
import '../services/api_service.dart';
import '../widgets/meal_card.dart';

class MealsScreen extends StatefulWidget {
  static const routeName = '/meals';

  final String categoryName;

  const MealsScreen({
    super.key,
    required this.categoryName,
  });

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<Meal>> _mealsFuture;
  List<Meal>? _categoryMeals;
  List<Meal> _filteredMeals = [];

  @override
  void initState() {
    super.initState();
    _mealsFuture = _apiService.fetchMealsByCategory(widget.categoryName);
  }

  void _filterMeals(String query) {
    if (_categoryMeals == null) return;

    setState(() {
      if (query.isEmpty) {
        _filteredMeals = _categoryMeals!;
      } else {
        _filteredMeals = _categoryMeals!
            .where((meal) => meal.name.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  void _onFavoriteToggle() {
    setState(() {
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Category: ${widget.categoryName}'),
        backgroundColor: Colors.orangeAccent,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Searching meals in ${widget.categoryName}',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onChanged: _filterMeals,
            ),
          ),

          Expanded(
            child: FutureBuilder<List<Meal>>(
              future: _mealsFuture,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error while loading: ${snapshot.error}'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.orangeAccent));
                }

                if (snapshot.hasData) {
                  if (_categoryMeals == null) {
                    _categoryMeals = snapshot.data!;
                    _filteredMeals = _categoryMeals!;
                  }

                  if (_filteredMeals.isEmpty) {
                    return Center(child: Text('No meals found in: ${widget.categoryName}.'));
                  }

                  return GridView.builder(
                    padding: const EdgeInsets.all(10.0),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.75,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: _filteredMeals.length,
                    itemBuilder: (context, index) {
                      return MealCard(
                        meal: _filteredMeals[index],
                        onFavoriteToggle: _onFavoriteToggle,
                      );
                    },
                  );
                }

                return const Center(child: Text('No data found.'));
              },
            ),
          ),
        ],
      ),
    );
  }
}