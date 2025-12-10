class Meal {
  int id;
  String name;
  String img;
  String? instruction;
  String? youtube;
  List<String>? ingredients;

  Meal({
    required this.id,
    required this.name,
    required this.img,
    this.instruction,
    this.youtube,
    this.ingredients,
  });

  static List<String>? _extractIngredients(Map<String, dynamic> data) {
    final List<String> extracted = [];

    if (data['strIngredient1'] == null) return null;

    for (int i = 1; i <= 20; i++) {
      final String? ingredient = data['strIngredient$i'];
      final String? measure = data['strMeasure$i'];

      if (ingredient != null && ingredient.isNotEmpty &&
          measure != null && measure.isNotEmpty) {
        extracted.add('$ingredient (${measure.trim()})');
      }
    }
    return extracted.isEmpty ? null : extracted;
  }

  Meal.fromJson(Map<String, dynamic> data)
      : id = int.parse(data['idMeal']),
        name = data['strMeal'],
        img = data['strMealThumb'],
        instruction = data['strInstructions'],
        youtube = data['strYoutube'],
        ingredients = _extractIngredients(data);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'img': img,
    'instruction': instruction,
    'youtube': youtube,
    'ingredients': ingredients,
  };
}
