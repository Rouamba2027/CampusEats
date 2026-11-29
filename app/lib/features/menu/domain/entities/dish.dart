import 'package:equatable/equatable.dart';

class Dish extends Equatable {
  final String id;
  final String name;
  final String description;
  final int priceFcfa;
  final String imageUrl;
  final String day;
  final bool isAvailable;
  final bool isFavorite;

  const Dish({
    required this.id,
    required this.name,
    required this.description,
    required this.priceFcfa,
    required this.imageUrl,
    required this.day,
    this.isAvailable = true,
    this.isFavorite = false,
  });

  Dish copyWith({bool? isFavorite, bool? isAvailable}) {
    return Dish(
      id: id,
      name: name,
      description: description,
      priceFcfa: priceFcfa,
      imageUrl: imageUrl,
      day: day,
      isAvailable: isAvailable ?? this.isAvailable,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        priceFcfa,
        imageUrl,
        day,
        isAvailable,
        isFavorite,
      ];
}
