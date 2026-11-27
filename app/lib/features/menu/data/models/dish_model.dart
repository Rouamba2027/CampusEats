import '../../domain/entities/dish.dart';

class DishModel extends Dish {
  const DishModel({
    required super.id,
    required super.name,
    required super.description,
    required super.priceFcfa,
    required super.imageUrl,
    required super.day,
    super.isAvailable,
    super.isFavorite,
  });

  factory DishModel.fromJson(Map<String, dynamic> json) {
    return DishModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      priceFcfa: json['priceFcfa'] as int,
      imageUrl: json['imageUrl'] as String? ?? '',
      day: json['day'] as String,
      isAvailable: json['isAvailable'] as bool? ?? true,
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'priceFcfa': priceFcfa,
        'imageUrl': imageUrl,
        'day': day,
        'isAvailable': isAvailable,
        'isFavorite': isFavorite,
      };
}
