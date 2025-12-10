import 'package:flutter/material.dart';
import '../services/favorites_service.dart';
import '../models/meal_model.dart';
import '../widgets/meal_card.dart';
import '../services/api_service.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FavoritesService _favoritesService = FavoritesService();
  final ApiService _apiService = ApiService();
  List<Meal> _favoriteMeals = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFavoriteMeals();
  }

  Future<void> _loadFavoriteMeals() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final favoriteIds = await _favoritesService.loadFavorites();
      final meals = await _apiService.fetchMealsByIds(favoriteIds);

      if (mounted) {
        setState(() {
          _favoriteMeals = meals;
          _isLoading = false;
        });
      }
    } catch (e) {
      print("Error loading favorite recipes: $e");
      if (mounted) {
        setState(() {
          _isLoading = false;
          _favoriteMeals = [];
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorite recipes'),
        backgroundColor: Colors.orange.shade400,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _favoriteMeals.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.favorite_border, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              "You don't have favorite recipes.",
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
          ],
        ),
      )
          : Padding(
        padding: const EdgeInsets.all(8.0),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 0.75,
          ),
          itemCount: _favoriteMeals.length,
          itemBuilder: (context, index) {
            final meal = _favoriteMeals[index];
            return MealCard(
              meal: meal,
              onFavoriteToggle: _loadFavoriteMeals,
            );
          },
        ),
      ),
    );
  }
}