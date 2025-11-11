import 'package:equatable/equatable.dart';
import 'menu_item_model.dart';

class OrderItemModel extends Equatable {
  final MenuItemModel menuItem;
  final int quantity;
  final double price;
  final String? notes;

  const OrderItemModel({
    required this.menuItem,
    required this.quantity,
    required this.price,
    this.notes,
  });

  double get total => price * quantity;

  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      menuItem: MenuItemModel.fromJson(json['menuItem']),
      quantity: json['quantity'] as int,
      price: (json['price'] as num).toDouble(),
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'menuItem': menuItem.toJson(),
      'quantity': quantity,
      'price': price,
      'notes': notes,
    };
  }

  OrderItemModel copyWith({
    MenuItemModel? menuItem,
    int? quantity,
    double? price,
    String? notes,
  }) {
    return OrderItemModel(
      menuItem: menuItem ?? this.menuItem,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [menuItem, quantity, price, notes];
}
