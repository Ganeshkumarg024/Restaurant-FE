import 'package:equatable/equatable.dart';

class MenuItemModel extends Equatable {
  final String id;
  final String categoryId;
  final String name;
  final String description;
  final double price;
  final String? imagePath;
  final bool isAvailable;
  final bool isVeg;
  final int? preparationTime;

  const MenuItemModel({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    this.imagePath,
    required this.isAvailable,
    required this.isVeg,
    this.preparationTime,
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      id: json['id'] as String,
      categoryId: json['categoryId'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      imagePath: json['imagePath'] as String?,
      isAvailable: json['isAvailable'] as bool? ?? true,
      isVeg: json['isVeg'] as bool? ?? true,
      preparationTime: json['preparationTime'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'categoryId': categoryId,
      'name': name,
      'description': description,
      'price': price,
      'imagePath': imagePath,
      'isAvailable': isAvailable,
      'isVeg': isVeg,
      'preparationTime': preparationTime,
    };
  }

  MenuItemModel copyWith({
    String? id,
    String? categoryId,
    String? name,
    String? description,
    double? price,
    String? imagePath,
    bool? isAvailable,
    bool? isVeg,
    int? preparationTime,
  }) {
    return MenuItemModel(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imagePath: imagePath ?? this.imagePath,
      isAvailable: isAvailable ?? this.isAvailable,
      isVeg: isVeg ?? this.isVeg,
      preparationTime: preparationTime ?? this.preparationTime,
    );
  }

  @override
  List<Object?> get props => [id, categoryId, name, description, price, imagePath, isAvailable, isVeg, preparationTime];
}
