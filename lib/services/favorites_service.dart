import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class FavoritesService {
  static const String _favoritesKey = 'favorite_meal_ids';

  Future<List<String>> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_favoritesKey);
    if (jsonString == null) {
      return [];
    }
    try {
      final List<dynamic> list = json.decode(jsonString);
      return list.map((item) => item.toString()).toList();
    } catch (e) {
      print("Error decoding favorites JSON: $e");
      return [];
    }
  }

  Future<void> toggleFavorite(String mealId) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = await loadFavorites();

    if (favorites.contains(mealId)) {
      favorites.remove(mealId);
      print('Removed $mealId from favorites.');
    } else {
      favorites.add(mealId);
      print('Added $mealId to favorites.');
    }

    final jsonString = json.encode(favorites);
    await prefs.setString(_favoritesKey, jsonString);
  }

  Future<bool> isFavorite(String mealId) async {
    final favorites = await loadFavorites();
    return favorites.contains(mealId);
  }
}