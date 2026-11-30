import 'package:flutter/material.dart';

class BakingIngredientData {
  final String category;
  final List<String> items;
  final String defaultUnit;
  final IconData icon;

  const BakingIngredientData({
    required this.category,
    required this.items,
    required this.defaultUnit,
    required this.icon,
  });
}

class BakingIngredientsDB {
  static const List<BakingIngredientData> categories = [
    BakingIngredientData(
      category: 'Flour',
      defaultUnit: 'g',
      icon: Icons.grass, // Wheat-like icon
      items: [
        'All Purpose Flour',
        'Maida',
        'Cake Flour',
        'Bread Flour',
        'Whole Wheat Flour',
        'Self Raising Flour',
        'Almond Flour',
        'Oats Flour',
        'Corn Flour',
        'Rice Flour',
        'Tapioca Flour',
        'Gluten Free Flour',
        'Cocoa Flour',
      ],
    ),
    BakingIngredientData(
      category: 'Sugar',
      defaultUnit: 'g',
      icon: Icons.grain,
      items: [
        'White Sugar',
        'Brown Sugar',
        'Dark Brown Sugar',
        'Light Brown Sugar',
        'Castor Sugar',
        'Icing Sugar',
        'Powdered Sugar',
        'Coconut Sugar',
        'Demerara Sugar',
        'Jaggery Powder',
        'Palm Sugar',
      ],
    ),
    BakingIngredientData(
      category: 'Chocolate',
      defaultUnit: 'g',
      icon: Icons.cookie,
      items: [
        'Dark Compound',
        'Milk Compound',
        'White Compound',
        'Cocoa Powder',
        'Dutch Cocoa Powder',
        'Dark Chocolate',
        'Milk Chocolate',
        'White Chocolate',
        'Chocolate Chips',
        'Dark Chocolate Chips',
        'Milk Chocolate Chips',
        'White Chocolate Chips',
        'Chocolate Syrup',
        'Nutella',
        'Chocolate Ganache',
        'Couverture Chocolate',
      ],
    ),
    BakingIngredientData(
      category: 'Dairy',
      defaultUnit: 'ml',
      icon: Icons.water_drop,
      items: [
        'Butter',
        'Unsalted Butter',
        'Salted Butter',
        'Ghee',
        'Milk',
        'Full Fat Milk',
        'Skimmed Milk',
        'Condensed Milk',
        'Evaporated Milk',
        'Whipping Cream',
        'Fresh Cream',
        'Heavy Cream',
        'Yogurt',
        'Curd',
        'Cream Cheese',
        'Cheese Spread',
        'Mozzarella Cheese',
      ],
    ),
    BakingIngredientData(
      category: 'Flavoring',
      defaultUnit: 'tsp',
      icon: Icons.science,
      items: [
        'Vanilla Essence',
        'Vanilla Extract',
        'Vanilla Bean Paste',
        'Almond Extract',
        'Coffee Powder',
        'Cinnamon Powder',
        'Nutmeg Powder',
        'Cardamom Powder',
        'Lemon Zest',
        'Orange Zest',
        'Rose Essence',
        'Butterscotch Essence',
      ],
    ),
    BakingIngredientData(
      category: 'Baking Essentials',
      defaultUnit: 'tsp',
      icon: Icons.egg_alt,
      items: [
        'Baking Powder',
        'Baking Soda',
        'Salt',
        'Vinegar',
        'Corn Syrup',
        'Honey',
        'Yeast',
        'Gelatin',
        'Agar Agar',
        'Corn Starch',
        'Citric Acid',
      ],
    ),
    BakingIngredientData(
      category: 'Fruits & Fillings',
      defaultUnit: 'g',
      icon: Icons.apple,
      items: [
        'Strawberry',
        'Blueberry',
        'Raspberry',
        'Blackberry',
        'Mango',
        'Banana',
        'Pineapple',
        'Apple Filling',
        'Cherry Filling',
        'Mixed Fruit Jam',
        'Fruit Crush',
        'Caramel Sauce',
      ],
    ),
    BakingIngredientData(
      category: 'Nuts & Toppings',
      defaultUnit: 'g',
      icon: Icons.park, // Tree/Nut like
      items: [
        'Almonds',
        'Cashews',
        'Pistachios',
        'Walnuts',
        'Hazelnuts',
        'Pecans',
        'Choco Vermicelli',
        'Sprinkles',
        'Oreo Crumbs',
        'Cookie Crumbs',
      ],
    ),
    BakingIngredientData(
      category: 'Cookies & Desserts',
      defaultUnit: 'g',
      icon: Icons.cake,
      items: [
        'Oreo',
        'Digestive Biscuits',
        'Lotus Biscoff',
        'Peanut Butter',
        'Marshmallows',
        'Caramel Spread',
        'Biscuit Crumbs',
      ],
    ),
    BakingIngredientData(
      category: 'Decoration',
      defaultUnit: 'g',
      icon: Icons.star,
      items: [
        'Fondant',
        'Ganache',
        'Buttercream',
        'Non-Dairy Cream',
        'Whipped Cream',
        'Edible Sprinkles',
        'Edible Gold Dust',
        'Edible Pearls',
        'Wafer Paper',
      ],
    ),
    BakingIngredientData(
      category: 'Packaging',
      defaultUnit: 'pieces',
      icon: Icons.inventory_2,
      items: [
        'Cake Box',
        'Cake Board',
        'Butter Paper',
        'Cupcake Liners',
        'Cake Topper',
        'Ribbon',
        'Pastry Box',
        'Muffin Tray',
      ],
    ),
  ];

  static List<String> getAllItems() {
    return categories.expand((cat) => cat.items).toList();
  }

  static String getDefaultUnit(String ingredientName) {
    for (var cat in categories) {
      if (cat.items.map((i) => i.toLowerCase()).contains(ingredientName.toLowerCase())) {
        return cat.defaultUnit;
      }
    }
    return 'g'; // Fallback
  }

  static String getCategoryFor(String ingredientName) {
    for (var cat in categories) {
      if (cat.items.map((i) => i.toLowerCase()).contains(ingredientName.toLowerCase())) {
        return cat.category;
      }
    }
    return 'Others'; // Fallback
  }

  static IconData getIconFor(String ingredientName) {
    for (var cat in categories) {
      if (cat.items.map((i) => i.toLowerCase()).contains(ingredientName.toLowerCase())) {
        return cat.icon;
      }
    }
    return Icons.eco; // Generic ingredient fallback
  }

  static IconData getIconForCategory(String categoryName) {
    for (var cat in categories) {
      if (cat.category.toLowerCase() == categoryName.toLowerCase()) {
        return cat.icon;
      }
    }
    return Icons.eco;
  }

  static double convertUnit(double amount, String fromUnit, String toUnit, String ingredientName) {
    if (fromUnit == toUnit) return amount;
    
    // Mass conversions
    if (fromUnit == 'kg' && toUnit == 'g') return amount * 1000.0;
    if (fromUnit == 'g' && toUnit == 'kg') return amount / 1000.0;
    
    // Volume conversions
    if (fromUnit == 'L' && toUnit == 'ml') return amount * 1000.0;
    if (fromUnit == 'ml' && toUnit == 'L') return amount / 1000.0;
    if (fromUnit == 'tbsp' && toUnit == 'tsp') return amount * 3.0;
    if (fromUnit == 'tsp' && toUnit == 'tbsp') return amount / 3.0;
    
    // Common density: grams per 1 tsp
    Map<String, double> gramsPerTsp = {
      'baking powder': 4.0,
      'baking soda': 4.8,
      'salt': 5.9,
      'sugar': 4.2,
      'water': 5.0,
      'milk': 5.0,
      'oil': 4.5,
      'vanilla': 4.2,
      'cocoa': 2.5,
      'cinnamon': 2.6,
      'coffee': 2.0,
    };
    
    double density = 5.0; // Default 1 tsp = 5g
    for (var key in gramsPerTsp.keys) {
      if (ingredientName.toLowerCase().contains(key)) {
        density = gramsPerTsp[key]!;
        break;
      }
    }
    
    // Convert to a common base (tsp)
    double amountInTsp = amount;
    if (fromUnit == 'g') amountInTsp = amount / density;
    else if (fromUnit == 'kg') amountInTsp = (amount * 1000.0) / density;
    else if (fromUnit == 'ml') amountInTsp = amount / 5.0;
    else if (fromUnit == 'L') amountInTsp = (amount * 1000.0) / 5.0;
    else if (fromUnit == 'tbsp') amountInTsp = amount * 3.0;
    
    // Convert from common base (tsp) to target
    if (toUnit == 'tsp') return amountInTsp;
    if (toUnit == 'g') return amountInTsp * density;
    if (toUnit == 'kg') return (amountInTsp * density) / 1000.0;
    if (toUnit == 'ml') return amountInTsp * 5.0;
    if (toUnit == 'L') return (amountInTsp * 5.0) / 1000.0;
    if (toUnit == 'tbsp') return amountInTsp / 3.0;
    
    return amount; // fallback
  }
}
