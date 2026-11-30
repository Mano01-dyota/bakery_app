class Recipe {
  String id;
  String name;
  double baseRecipeWeight;
  List<RecipeIngredient> ingredients;
  bool isFavorite;
  String imagePath;
  String category;
  int bakingTime;
  int yieldAmount;
  String difficultyLevel;
  double packagingCost;
  double electricityCost;
  double deliveryCost;
  double laborCost;
  double taxPercentage;
  double profitMarginPercentage;
  double targetQuantity;
  double ovenWatts;
  int electricityHours;
  int electricityMinutes;
  double electricityRate;
  double cakeBoxCost;
  double cakeBoardCost;
  double ribbonCost;
  double stickersCost;
  String baseRecipeUnit;
  String targetQuantityUnit;

  Recipe({
    required this.id,
    required this.name,
    required this.baseRecipeWeight,
    required this.ingredients,
    this.isFavorite = false,
    this.imagePath = '',
    this.category = 'General',
    this.bakingTime = 0,
    this.yieldAmount = 1,
    this.difficultyLevel = 'Easy',
    this.packagingCost = 0.0,
    this.electricityCost = 0.0,
    this.deliveryCost = 0.0,
    this.laborCost = 0.0,
    this.taxPercentage = 0.0,
    this.profitMarginPercentage = 0.0,
    this.targetQuantity = 1000.0,
    this.ovenWatts = 2000.0,
    this.electricityHours = 0,
    this.electricityMinutes = 30,
    this.electricityRate = 8.0,
    this.cakeBoxCost = 0.0,
    this.cakeBoardCost = 0.0,
    this.ribbonCost = 0.0,
    this.stickersCost = 0.0,
    this.baseRecipeUnit = 'g',
    this.targetQuantityUnit = 'g',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'baseRecipeWeight': baseRecipeWeight,
      'ingredients': ingredients.map((e) => e.toJson()).toList(),
      'isFavorite': isFavorite,
      'imagePath': imagePath,
      'category': category,
      'bakingTime': bakingTime,
      'yieldAmount': yieldAmount,
      'difficultyLevel': difficultyLevel,
      'packagingCost': packagingCost,
      'electricityCost': electricityCost,
      'deliveryCost': deliveryCost,
      'laborCost': laborCost,
      'taxPercentage': taxPercentage,
      'profitMarginPercentage': profitMarginPercentage,
      'targetQuantity': targetQuantity,
      'ovenWatts': ovenWatts,
      'electricityHours': electricityHours,
      'electricityMinutes': electricityMinutes,
      'electricityRate': electricityRate,
      'cakeBoxCost': cakeBoxCost,
      'cakeBoardCost': cakeBoardCost,
      'ribbonCost': ribbonCost,
      'stickersCost': stickersCost,
      'baseRecipeUnit': baseRecipeUnit,
      'targetQuantityUnit': targetQuantityUnit,
    };
  }

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      baseRecipeWeight: (json['baseRecipeWeight'] ?? 0).toDouble(),
      ingredients: (json['ingredients'] as List<dynamic>?)
              ?.map((e) => RecipeIngredient.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      isFavorite: json['isFavorite'] ?? false,
      imagePath: json['imagePath'] ?? '',
      category: json['category'] ?? 'General',
      bakingTime: json['bakingTime'] ?? 0,
      yieldAmount: json['yieldAmount'] ?? 1,
      difficultyLevel: json['difficultyLevel'] ?? 'Easy',
      packagingCost: (json['packagingCost'] ?? 0).toDouble(),
      electricityCost: (json['electricityCost'] ?? 0).toDouble(),
      deliveryCost: (json['deliveryCost'] ?? 0).toDouble(),
      laborCost: (json['laborCost'] ?? 0).toDouble(),
      taxPercentage: (json['taxPercentage'] ?? 0).toDouble(),
      profitMarginPercentage: (json['profitMarginPercentage'] ?? 0).toDouble(),
      targetQuantity: (json['targetQuantity'] ?? 1000.0).toDouble(),
      ovenWatts: (json['ovenWatts'] ?? 2000.0).toDouble(),
      electricityHours: json['electricityHours'] ?? 0,
      electricityMinutes: json['electricityMinutes'] ?? 30,
      electricityRate: (json['electricityRate'] ?? 8.0).toDouble(),
      cakeBoxCost: (json['cakeBoxCost'] ?? 0).toDouble(),
      cakeBoardCost: (json['cakeBoardCost'] ?? 0).toDouble(),
      ribbonCost: (json['ribbonCost'] ?? 0).toDouble(),
      stickersCost: (json['stickersCost'] ?? 0).toDouble(),
      baseRecipeUnit: json['baseRecipeUnit'] ?? 'g',
      targetQuantityUnit: json['targetQuantityUnit'] ?? 'g',
    );
  }
}

class RecipeIngredient {
  String ingredientId;
  String name;
  double quantity;
  String unit;
  double purchaseQuantity;
  double purchasePrice;
  String purchaseUnit;

  RecipeIngredient({
    required this.ingredientId,
    required this.name,
    required this.quantity,
    required this.unit,
    this.purchaseQuantity = 1000.0,
    this.purchasePrice = 0.0,
    this.purchaseUnit = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'ingredientId': ingredientId,
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'purchaseQuantity': purchaseQuantity,
      'purchasePrice': purchasePrice,
      'purchaseUnit': purchaseUnit.isEmpty ? unit : purchaseUnit,
    };
  }

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    return RecipeIngredient(
      ingredientId: json['ingredientId'] ?? '',
      name: json['name'] ?? '',
      quantity: (json['quantity'] ?? 0).toDouble(),
      unit: json['unit'] ?? '',
      purchaseQuantity: (json['purchaseQuantity'] ?? 1000.0).toDouble(),
      purchasePrice: (json['purchasePrice'] ?? 0).toDouble(),
      purchaseUnit: json['purchaseUnit'] ?? json['unit'] ?? '',
    );
  }
}
