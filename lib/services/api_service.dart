import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category_model.dart';
import '../models/meal_model.dart';

class ApiService {

  Future<List<Category>> fetchCategories() async {
    List<Category> categoriesList = [];

    final response = await http.get(
      Uri.parse('https://www.themealdb.com/api/json/v1/1/categories.php'),
    );

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);

      final List<dynamic> categoriesJson = jsonResponse['categories'] as List<dynamic>? ?? [];

      categoriesList = categoriesJson
          .map((categoryJson) => Category.fromJson(categoryJson as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Failed to load categories. Status code: ${response.statusCode}');
    }

    return categoriesList;
  }

  Future<List<Meal>> fetchMealsByCategory(String categoryName) async {
    List<Meal> mealsList = [];

    final response = await http.get(
      Uri.parse('https://www.themealdb.com/api/json/v1/1/filter.php?c=$categoryName'),
    );

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      final List<dynamic>? mealsJson = jsonResponse['meals'] as List<dynamic>?;

      if (mealsJson != null) {
        mealsList = mealsJson
            .map((mealJson) => Meal.fromJson(mealJson as Map<String, dynamic>))
            .toList();
      }
    } else {
      throw Exception('Failed to load meals for category $categoryName. Status code: ${response.statusCode}');
    }

    return mealsList;
  }

  Future<List<Meal>> fetchMealsByIds(List<String> ids) async {
    final List<Future<Meal>> mealFutures = List<Future<Meal>>.from(ids.map((id) {
      final mealId = int.tryParse(id);

      if (mealId == null) {
        return Future.error('Invalid meal ID: $id');
      }
      return fetchRecipeDetails(mealId);
    }));

    final meals = await Future.wait(mealFutures);
    return meals;
  }

  Future<Meal> fetchRecipeDetails(int id) async {
    final response = await http.get(
      Uri.parse('https://www.themealdb.com/api/json/v1/1/lookup.php?i=$id'),
    );

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      final List<dynamic>? mealsJson = jsonResponse['meals'] as List<dynamic>?;

      if (mealsJson != null && mealsJson.isNotEmpty) {
        return Meal.fromJson(mealsJson.first as Map<String, dynamic>);
      }
      throw Exception('Recipe with ID $id not found in response.');
    } else {
      throw Exception('Failed to load recipe details for ID $id. Status code: ${response.statusCode}');
    }
  }

  Future<Meal> fetchRandomRecipe() async {
    final response = await http.get(
      Uri.parse('https://www.themealdb.com/api/json/v1/1/random.php'),
    );

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      final List<dynamic>? mealsJson = jsonResponse['meals'] as List<dynamic>?;

      if (mealsJson != null && mealsJson.isNotEmpty) {
        return Meal.fromJson(mealsJson.first as Map<String, dynamic>);
      }
      throw Exception('Random recipe not found in response.');
    } else {
      throw Exception('Failed to load random recipe. Status code: ${response.statusCode}');
    }
  }

  Future<List<Meal>> searchMeals(String query) async {
    List<Meal> mealsList = [];

    final response = await http.get(
      Uri.parse('https://www.themealdb.com/api/json/v1/1/search.php?s=$query'),
    );

    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      final List<dynamic>? mealsJson = jsonResponse['meals'] as List<dynamic>?;

      if (mealsJson != null) {
        mealsList = mealsJson
            .map((mealJson) => Meal.fromJson(mealJson as Map<String, dynamic>))
            .toList();
      }
    } else {
      throw Exception('Failed to search meals for query $query. Status code: ${response.statusCode}');
    }

    return mealsList;
  }
}