class FoodTracker {
  String? id;
  String? foodDate;
  String? foodMeal;
  String? foodName;
  double? foodPrice;
  int? foodPerson;
  String? foodImageUrl;

  FoodTracker({
    this.id,
    this.foodDate,
    this.foodMeal,
    this.foodName,
    this.foodPrice,
    this.foodPerson,
    this.foodImageUrl,
  });

  factory FoodTracker.fromJson(Map<String, dynamic> json) {
    return FoodTracker(
      id: json['id'],
      foodDate: json['foodDate'],
      foodMeal: json['foodMeal'],
      foodName: json['foodName'],
      foodPrice: (json['foodPrice'] as num?)?.toDouble(),
      foodPerson: json['foodPerson'],
      foodImageUrl: json['foodImageUrl'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'foodDate': foodDate,
      'foodMeal': foodMeal,
      'foodName': foodName,
      'foodPrice': foodPrice,
      'foodPerson': foodPerson,
      'foodImageUrl': foodImageUrl,
    };
  }
}
