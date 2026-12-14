import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  RecipeStore() : _recipes = _seedRecipes();

  final List<Recipe> _recipes;
  int _nextId = 100;

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  List<Recipe> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return recipes;
    return _recipes
        .where((r) =>
            r.title.toLowerCase().contains(q) ||
            r.category.toLowerCase().contains(q) ||
            r.ingredients.any((i) => i.toLowerCase().contains(q)))
        .toList(growable: false);
  }

  Recipe? byId(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) return recipe;
    }
    return null;
  }

  void toggleFavorite(String id) {
    final recipe = byId(id);
    if (recipe == null) return;
    recipe.favorite = !recipe.favorite;
    notifyListeners();
  }

  Recipe addRecipe({
    required String title,
    required String description,
    required String emoji,
    required String category,
    required int minutes,
    required List<String> ingredients,
    required List<String> steps,
  }) {
    final recipe = Recipe(
      id: 'r${_nextId++}',
      title: title.trim(),
      description: description.trim(),
      emoji: emoji.trim().isEmpty ? '🍽️' : emoji.trim(),
      category: category.trim().isEmpty ? 'Dinner' : category.trim(),
      minutes: minutes,
      ingredients: ingredients,
      steps: steps,
    );
    _recipes.insert(0, recipe);
    notifyListeners();
    return recipe;
  }
}

List<Recipe> _seedRecipes() {
  return [
    Recipe(
      id: 'r1',
      title: 'Creamy Tomato Pasta',
      description:
          'A weeknight comfort bowl with a silky tomato cream sauce and fresh basil.',
      emoji: '🍝',
      category: 'Dinner',
      minutes: 25,
      ingredients: [
        '300 g spaghetti',
        '2 tbsp olive oil',
        '1 onion, finely chopped',
        '2 garlic cloves, minced',
        '400 g crushed tomatoes',
        '120 ml heavy cream',
        'Handful of fresh basil',
        'Parmesan, to serve',
      ],
      steps: [
        'Cook the spaghetti in salted water until al dente.',
        'Sauté onion in olive oil until soft, then add garlic.',
        'Pour in crushed tomatoes and simmer for 10 minutes.',
        'Stir in cream and season with salt and pepper.',
        'Toss the pasta through the sauce and finish with basil and parmesan.',
      ],
      favorite: true,
    ),
    Recipe(
      id: 'r2',
      title: 'Lemon Blueberry Pancakes',
      description:
          'Fluffy weekend pancakes brightened with lemon zest and bursting blueberries.',
      emoji: '🥞',
      category: 'Breakfast',
      minutes: 20,
      ingredients: [
        '150 g flour',
        '2 tsp baking powder',
        '1 tbsp sugar',
        '1 egg',
        '200 ml milk',
        'Zest of 1 lemon',
        '150 g blueberries',
        'Butter for frying',
      ],
      steps: [
        'Whisk flour, baking powder and sugar together.',
        'Beat in the egg, milk and lemon zest until smooth.',
        'Fold in the blueberries gently.',
        'Fry spoonfuls in butter until golden on both sides.',
        'Serve warm with maple syrup.',
      ],
    ),
    Recipe(
      id: 'r3',
      title: 'Roasted Veggie Bowl',
      description:
          'A colourful grain bowl packed with roasted vegetables and a tahini drizzle.',
      emoji: '🥗',
      category: 'Lunch',
      minutes: 35,
      ingredients: [
        '200 g quinoa',
        '1 sweet potato, cubed',
        '1 red pepper, sliced',
        '1 courgette, sliced',
        '2 tbsp olive oil',
        '2 tbsp tahini',
        '1 lemon',
        'Handful of spinach',
      ],
      steps: [
        'Heat the oven to 200°C and roast the vegetables in olive oil for 25 minutes.',
        'Cook the quinoa according to the packet instructions.',
        'Whisk tahini with lemon juice and a splash of water.',
        'Build bowls with quinoa, spinach and roasted vegetables.',
        'Drizzle with tahini dressing and serve.',
      ],
    ),
  ];
}
