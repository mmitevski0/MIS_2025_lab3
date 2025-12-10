import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../services/api_service.dart';
import '../widgets/category_card.dart';
import 'meals.dart';
import 'favorites.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Category>> _categoriesFuture;
  final ApiService _mealService = ApiService();
  final TextEditingController _searchController = TextEditingController();
  List<Category>? _allCategories;
  List<Category> _filteredCategories = [];

  @override
  void initState() {
    super.initState();
    _categoriesFuture = _mealService.fetchCategories();
  }

  void _filterCategories(String query) {
    if (_allCategories == null) return;

    setState(() {
      if (query.isEmpty) {
        _filteredCategories = _allCategories!;
      } else {
        _filteredCategories = _allCategories!
            .where((category) =>
        category.name.toLowerCase().contains(query.toLowerCase()) ||
            category.description.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  void _navigateToMeals(Category category) {
    Navigator.pushNamed(
      context,
      MealsScreen.routeName,
      arguments: category.name,
    );
  }

  void _fetchRandomRecipe() {
    Navigator.pushNamed(
      context,
      '/details',
      arguments: 0,
    );
  }

  void _navigateToFavorites() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const FavoritesScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal categories'),
        backgroundColor: Colors.orange.shade400,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            tooltip: 'Favorite recipes',
            onPressed: _navigateToFavorites,
          ),
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: 'Random recipe',
            onPressed: _fetchRandomRecipe,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search categories',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onChanged: _filterCategories,
            ),
          ),

          Expanded(
            child: FutureBuilder<List<Category>>(
              future: _categoriesFuture,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error while loading: ${snapshot.error}'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Colors.orange));
                }

                if (snapshot.hasData) {
                  if (_allCategories == null) {
                    _allCategories = snapshot.data!;
                    _filteredCategories = _allCategories!;
                  }

                  if (_filteredCategories.isEmpty) {
                    return const Center(child: Text('No categories found.'));
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(8.0),
                    itemCount: _filteredCategories.length,
                    itemBuilder: (context, index) {
                      final category = _filteredCategories[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: CategoryCard(
                          category: category,
                          onTap: () => _navigateToMeals(category),
                        ),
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