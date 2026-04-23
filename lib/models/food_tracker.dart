// lib/models/food_tracker.dart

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

  factory FoodTracker.fromJson(Map<String, dynamic> json) => FoodTracker(
        id: json['id'],
        foodDate: json['foodDate'],
        foodMeal: json['foodMeal'],
        foodName: json['foodName'],
        foodPrice: json['foodPrice'] != null ? double.parse(json['foodPrice'].toString()) : null,
        foodPerson: json['foodPerson'],
        foodImageUrl: json['foodImageUrl'],
      );

  Map<String, dynamic> toJson() => {
        if (id != null) 'id': id,
        'foodDate': foodDate,
        'foodMeal': foodMeal,
        'foodName': foodName,
        'foodPrice': foodPrice,
        'foodPerson': foodPerson,
        'foodImageUrl': foodImageUrl,
      };
}