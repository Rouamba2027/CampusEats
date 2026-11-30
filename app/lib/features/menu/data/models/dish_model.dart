import '../../domain/entities/dish.dart';
import '../../../../core/config/app_config.dart';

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
    final rawPrice = json['priceFcfa'] ?? json['price'] ?? 0;
    final price =
        (rawPrice is num)
            ? rawPrice.toInt()
            : int.tryParse(rawPrice.toString()) ?? 0;

    return DishModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      priceFcfa: price,
      imageUrl: AppConfig.resolveImageUrl(json['imageUrl'] as String? ?? ''),
      day: json['day'] as String? ?? '',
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
