class AppOrder {
  String id;
  String customerName;
  String customerPhone;
  String productName;
  double quantity;
  String notes;
  double amount;
  String paymentMethod;
  DateTime orderDate;
  DateTime deliveryDate;
  String orderStatus; // Pending, Preparing, Baking, Decorating, Ready, Delivered
  String paymentStatus; // Pending, Paid
  double profitGenerated;
  String unit;
  String pickupType; // 'Self' or 'Delivery'
  String? deliveryPersonName;
  double deliveryCharge;

  AppOrder({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    required this.productName,
    required this.quantity,
    this.unit = 'pieces',
    this.notes = '',
    required this.amount,
    required this.paymentMethod,
    required this.orderDate,
    required this.deliveryDate,
    required this.orderStatus,
    this.paymentStatus = 'Pending',
    this.profitGenerated = 0.0,
    this.pickupType = 'Self',
    this.deliveryPersonName,
    this.deliveryCharge = 0.0,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'productName': productName,
      'quantity': quantity,
      'notes': notes,
      'amount': amount,
      'paymentMethod': paymentMethod,
      'orderDate': orderDate.toIso8601String(),
      'deliveryDate': deliveryDate.toIso8601String(),
      'orderStatus': orderStatus,
      'paymentStatus': paymentStatus,
      'profitGenerated': profitGenerated,
      'unit': unit,
      'pickupType': pickupType,
      'deliveryPersonName': deliveryPersonName,
      'deliveryCharge': deliveryCharge,
    };
  }

  factory AppOrder.fromJson(Map<String, dynamic> json) {
    return AppOrder(
      id: json['id'] ?? '',
      customerName: json['customerName'] ?? '',
      customerPhone: json['customerPhone'] ?? '',
      productName: json['productName'] ?? '',
      quantity: (json['quantity'] ?? 0).toDouble(),
      notes: json['notes'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      paymentMethod: json['paymentMethod'] ?? '',
      orderDate: DateTime.parse(json['orderDate'] ?? DateTime.now().toIso8601String()),
      deliveryDate: DateTime.parse(json['deliveryDate'] ?? DateTime.now().toIso8601String()),
      orderStatus: json['orderStatus'] ?? 'Pending',
      paymentStatus: json['paymentStatus'] ?? 'Pending',
      profitGenerated: (json['profitGenerated'] ?? 0).toDouble(),
      unit: json['unit'] ?? 'pieces',
      pickupType: json['pickupType'] ?? 'Self',
      deliveryPersonName: json['deliveryPersonName'],
      deliveryCharge: (json['deliveryCharge'] ?? 0).toDouble(),
    );
  }
}
