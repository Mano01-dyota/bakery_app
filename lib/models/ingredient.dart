class Ingredient {
  String id;
  String name;
  String category;
  double quantityAvailable;
  String unit;
  double purchasePrice;
  String supplierName;
  DateTime? expiryDate;
  String notes;
  double totalStockAdded;
  double totalStockUsed;
  List<IngredientTransaction> history;

  Ingredient({
    required this.id,
    required this.name,
    required this.category,
    required this.quantityAvailable,
    required this.unit,
    required this.purchasePrice,
    this.supplierName = '',
    this.expiryDate,
    this.notes = '',
    this.totalStockAdded = 0.0,
    this.totalStockUsed = 0.0,
    this.history = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'quantityAvailable': quantityAvailable,
      'unit': unit,
      'purchasePrice': purchasePrice,
      'supplierName': supplierName,
      'expiryDate': expiryDate?.toIso8601String(),
      'notes': notes,
      'totalStockAdded': totalStockAdded,
      'totalStockUsed': totalStockUsed,
      'history': history.map((e) => e.toJson()).toList(),
    };
  }

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      quantityAvailable: (json['quantityAvailable'] ?? 0).toDouble(),
      unit: json['unit'] ?? '',
      purchasePrice: (json['purchasePrice'] ?? 0).toDouble(),
      supplierName: json['supplierName'] ?? '',
      expiryDate: json['expiryDate'] != null ? DateTime.parse(json['expiryDate']) : null,
      notes: json['notes'] ?? '',
      totalStockAdded: (json['totalStockAdded'] ?? 0).toDouble(),
      totalStockUsed: (json['totalStockUsed'] ?? 0).toDouble(),
      history: (json['history'] as List<dynamic>?)
              ?.map((e) => IngredientTransaction.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class IngredientTransaction {
  String type; // 'Added' or 'Reduced'
  double amount;
  DateTime date;

  IngredientTransaction({
    required this.type,
    required this.amount,
    required this.date,
  });

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'amount': amount,
      'date': date.toIso8601String(),
    };
  }

  factory IngredientTransaction.fromJson(Map<String, dynamic> json) {
    return IngredientTransaction(
      type: json['type'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      date: DateTime.parse(json['date'] ?? DateTime.now().toIso8601String()),
    );
  }
}
