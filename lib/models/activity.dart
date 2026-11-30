class AppActivity {
  String id;
  String title;
  String description;
  DateTime timestamp;
  String type; // 'order_placed', 'payment_confirmed', 'status_changed', 'delivery_assigned', etc.
  String? referenceId; // e.g., the order ID
  
  AppActivity({
    required this.id,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.type,
    this.referenceId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'timestamp': timestamp.toIso8601String(),
      'type': type,
      'referenceId': referenceId,
    };
  }

  factory AppActivity.fromJson(Map<String, dynamic> json) {
    return AppActivity(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      timestamp: DateTime.parse(json['timestamp'] ?? DateTime.now().toIso8601String()),
      type: json['type'] ?? 'generic',
      referenceId: json['referenceId'],
    );
  }
}
