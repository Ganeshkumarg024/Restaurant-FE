import 'dart:convert';
import 'package:flutter/services.dart';

class MockDataService {
  // Load mock menu data
  static Future<List<Map<String, dynamic>>> loadMenuData() async {
    final String response = await rootBundle.loadString('assets/data/mock_menu.json');
    final List<dynamic> data = json.decode(response);
    return data.cast<Map<String, dynamic>>();
  }

  // Load mock orders data
  static Future<List<Map<String, dynamic>>> loadOrdersData() async {
    final String response = await rootBundle.loadString('assets/data/mock_orders.json');
    final List<dynamic> data = json.decode(response);
    return data.cast<Map<String, dynamic>>();
  }

  // Load mock reports data
  static Future<Map<String, dynamic>> loadReportsData() async {
    final String response = await rootBundle.loadString('assets/data/mock_reports.json');
    return json.decode(response);
  }

  // Generate mock menu data (if no JSON file)
  static List<Map<String, dynamic>> getMockMenu() {
    return [
      {
        'id': '1',
        'name': 'Margherita Pizza',
        'category': 'Main Course',
        'price': 12.50,
        'description': 'Classic pizza with tomato sauce and mozzarella',
        'image': 'pizza.jpg',
        'isAvailable': true,
      },
      {
        'id': '2',
        'name': 'Classic Burger',
        'category': 'Main Course',
        'price': 14.00,
        'description': 'Juicy beef patty with cheese and lettuce',
        'image': 'burger.jpg',
        'isAvailable': true,
      },
      {
        'id': '3',
        'name': 'Caesar Salad',
        'category': 'Starters',
        'price': 10.00,
        'description': 'Fresh romaine lettuce with Caesar dressing',
        'image': 'salad.jpg',
        'isAvailable': false,
      },
      {
        'id': '4',
        'name': 'Spaghetti Carbonara',
        'category': 'Main Course',
        'price': 15.50,
        'description': 'Creamy pasta with bacon and parmesan',
        'image': 'pasta.jpg',
        'isAvailable': true,
      },
      {
        'id': '5',
        'name': 'Grilled Salmon',
        'category': 'Main Course',
        'price': 18.00,
        'description': 'Fresh salmon with herbs and lemon',
        'image': 'salmon.jpg',
        'isAvailable': true,
      },
      {
        'id': '6',
        'name': 'Chocolate Lava Cake',
        'category': 'Desserts',
        'price': 8.50,
        'description': 'Warm chocolate cake with molten center',
        'image': 'cake.jpg',
        'isAvailable': true,
      },
      {
        'id': '7',
        'name': 'Mojito',
        'category': 'Drinks',
        'price': 6.50,
        'description': 'Refreshing mint and lime cocktail',
        'image': 'mojito.jpg',
        'isAvailable': true,
      },
      {
        'id': '8',
        'name': 'Crispy French Fries',
        'category': 'Starters',
        'price': 5.00,
        'description': 'Served with house ketchup',
        'image': 'fries.jpg',
        'isAvailable': true,
      },
    ];
  }
}
