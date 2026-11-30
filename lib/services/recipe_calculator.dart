import '../models/recipe.dart';

class RecipeCalculator {
  static List<RecipeIngredient> scaleRecipe(Recipe recipe, double targetWeight) {
    if (recipe.baseRecipeWeight <= 0) return [];
    
    double scaleFactor = targetWeight / recipe.baseRecipeWeight;
    
    return recipe.ingredients.map((ingredient) {
      return RecipeIngredient(
        ingredientId: ingredient.ingredientId,
        name: ingredient.name,
        quantity: ingredient.quantity * scaleFactor,
        unit: ingredient.unit,
      );
    }).toList();
  }
}
