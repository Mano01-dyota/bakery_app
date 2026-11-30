class BakerySettings {
  String bakeryName;
  String logoBase64;
  String gstNumber;
  String address;
  String state;
  String pincode;
  String phoneNumber;
  String personalMobile;
  String email;
  bool isDarkMode;

  // Onboarding & FTUE states
  bool hasSeenOnboarding;
  bool hasSeenInventoryTour;
  bool hasSeenRecipeTour;
  bool hasSeenCostingTour;
  bool hasSeenOrdersTour;
  bool hasSeenReportsTour;
  
  bool hasAddedFirstIngredient;
  bool hasCreatedFirstRecipe;
  bool hasCalculatedCost;
  bool hasCreatedFirstOrder;
  bool hasExportedPDF;

  BakerySettings({
    this.bakeryName = 'My Premium Bakery',
    this.logoBase64 = '',
    this.gstNumber = '',
    this.address = '',
    this.state = '',
    this.pincode = '',
    this.phoneNumber = '',
    this.personalMobile = '',
    this.email = '',
    this.isDarkMode = false,
    this.hasSeenOnboarding = false,
    this.hasSeenInventoryTour = false,
    this.hasSeenRecipeTour = false,
    this.hasSeenCostingTour = false,
    this.hasSeenOrdersTour = false,
    this.hasSeenReportsTour = false,
    this.hasAddedFirstIngredient = false,
    this.hasCreatedFirstRecipe = false,
    this.hasCalculatedCost = false,
    this.hasCreatedFirstOrder = false,
    this.hasExportedPDF = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'bakeryName': bakeryName,
      'logoBase64': logoBase64,
      'gstNumber': gstNumber,
      'address': address,
      'state': state,
      'pincode': pincode,
      'phoneNumber': phoneNumber,
      'personalMobile': personalMobile,
      'email': email,
      'isDarkMode': isDarkMode,
      'hasSeenOnboarding': hasSeenOnboarding,
      'hasSeenInventoryTour': hasSeenInventoryTour,
      'hasSeenRecipeTour': hasSeenRecipeTour,
      'hasSeenCostingTour': hasSeenCostingTour,
      'hasSeenOrdersTour': hasSeenOrdersTour,
      'hasSeenReportsTour': hasSeenReportsTour,
      'hasAddedFirstIngredient': hasAddedFirstIngredient,
      'hasCreatedFirstRecipe': hasCreatedFirstRecipe,
      'hasCalculatedCost': hasCalculatedCost,
      'hasCreatedFirstOrder': hasCreatedFirstOrder,
      'hasExportedPDF': hasExportedPDF,
    };
  }

  factory BakerySettings.fromJson(Map<String, dynamic> json) {
    // If the json does not contain 'hasSeenOnboarding', this is a legacy user updating the app.
    // We should not force them through the new user onboarding and tours.
    final bool isLegacyUser = !json.containsKey('hasSeenOnboarding');

    return BakerySettings(
      bakeryName: json['bakeryName'] ?? 'My Premium Bakery',
      logoBase64: json['logoBase64'] ?? '',
      gstNumber: json['gstNumber'] ?? '',
      address: json['address'] ?? '',
      state: json['state'] ?? '',
      pincode: json['pincode'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      personalMobile: json['personalMobile'] ?? '',
      email: json['email'] ?? '',
      isDarkMode: json['isDarkMode'] ?? false,
      hasSeenOnboarding: json['hasSeenOnboarding'] ?? isLegacyUser,
      hasSeenInventoryTour: json['hasSeenInventoryTour'] ?? isLegacyUser,
      hasSeenRecipeTour: json['hasSeenRecipeTour'] ?? isLegacyUser,
      hasSeenCostingTour: json['hasSeenCostingTour'] ?? isLegacyUser,
      hasSeenOrdersTour: json['hasSeenOrdersTour'] ?? isLegacyUser,
      hasSeenReportsTour: json['hasSeenReportsTour'] ?? isLegacyUser,
      hasAddedFirstIngredient: json['hasAddedFirstIngredient'] ?? isLegacyUser,
      hasCreatedFirstRecipe: json['hasCreatedFirstRecipe'] ?? isLegacyUser,
      hasCalculatedCost: json['hasCalculatedCost'] ?? isLegacyUser,
      hasCreatedFirstOrder: json['hasCreatedFirstOrder'] ?? isLegacyUser,
      hasExportedPDF: json['hasExportedPDF'] ?? isLegacyUser,
    );
  }
}
