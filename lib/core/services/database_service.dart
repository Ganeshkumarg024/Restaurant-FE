import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart';
import '../../data/models/menu_item_model.dart';
import '../../data/models/order_model.dart';
import '../../data/models/order_item_model.dart';
import '../../data/services/category_service.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  // In-memory storage for web platform
  final List<CategoryDto> _webCategories = [];
  final List<MenuItemModel> _webMenuItems = [];
  final List<OrderModel> _webOrders = [];
  final List<Map<String, dynamic>> _webSyncQueue = [];

  factory DatabaseService() => _instance;

  DatabaseService._internal();

  Future<Database?> get database async {
    if (kIsWeb) return null; // Web doesn't support SQLite
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'restaurant_billing.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create categories table
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        displayOrder INTEGER NOT NULL,
        isActive INTEGER DEFAULT 1
      )
    ''');

    // Create menu_items table
    await db.execute('''
      CREATE TABLE menu_items (
        id TEXT PRIMARY KEY,
        categoryId TEXT NOT NULL,
        name TEXT NOT NULL,
        description TEXT,
        price REAL NOT NULL,
        imagePath TEXT,
        isAvailable INTEGER DEFAULT 1,
        isVeg INTEGER DEFAULT 1,
        preparationTime INTEGER,
        lastSync INTEGER
      )
    ''');

    // Create orders table
    await db.execute('''
      CREATE TABLE orders (
        id TEXT PRIMARY KEY,
        orderNumber TEXT NOT NULL,
        tableId TEXT,
        tableName TEXT,
        customerName TEXT,
        customerPhone TEXT,
        orderStatus TEXT NOT NULL,
        orderType TEXT NOT NULL,
        subtotal REAL NOT NULL,
        taxAmount REAL NOT NULL,
        serviceCharge REAL NOT NULL,
        totalAmount REAL NOT NULL,
        createdAt TEXT NOT NULL,
        lastSync INTEGER
      )
    ''');

    // Create order_items table
    await db.execute('''
      CREATE TABLE order_items (
        id TEXT PRIMARY KEY,
        orderId TEXT NOT NULL,
        menuItemId TEXT NOT NULL,
        itemName TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        unitPrice REAL NOT NULL,
        totalPrice REAL NOT NULL,
        specialInstructions TEXT,
        status TEXT,
        FOREIGN KEY (orderId) REFERENCES orders (id)
      )
    ''');

    // Create sync_queue table for pending sync operations
    await db.execute('''
      CREATE TABLE sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        entityType TEXT NOT NULL,
        entityId TEXT NOT NULL,
        operation TEXT NOT NULL,
        payload TEXT NOT NULL,
        createdAt INTEGER NOT NULL
      )
    ''');
  }

  // Category operations
  Future<void> insertCategory(CategoryDto category) async {
    if (kIsWeb) {
      // Web platform - use in-memory storage
      final existingIndex = _webCategories.indexWhere((c) => c.id == category.id);
      if (existingIndex >= 0) {
        _webCategories[existingIndex] = category;
      } else {
        _webCategories.add(category);
      }
      return;
    }

    final db = await database;
    if (db != null) {
      await db.insert(
        'categories',
        {
          'id': category.id,
          'name': category.name,
          'displayOrder': category.displayOrder,
          'isActive': category.isActive == true ? 1 : 0,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<List<CategoryDto>> getCategories() async {
    if (kIsWeb) {
      // Web platform - return in-memory storage
      return List.from(_webCategories);
    }

    final db = await database;
    if (db == null) return [];

    final List<Map<String, dynamic>> maps = await db.query('categories');
    return List.generate(maps.length, (i) {
      return CategoryDto(
        id: maps[i]['id'],
        name: maps[i]['name'],
        displayOrder: maps[i]['displayOrder'],
        isActive: maps[i]['isActive'] == 1,
      );
    });
  }

  // Menu item operations
  Future<void> insertMenuItem(MenuItemModel menuItem) async {
    if (kIsWeb) {
      // Web platform - use in-memory storage
      final existingIndex = _webMenuItems.indexWhere((m) => m.id == menuItem.id);
      if (existingIndex >= 0) {
        _webMenuItems[existingIndex] = menuItem;
      } else {
        _webMenuItems.add(menuItem);
      }
      return;
    }

    final db = await database;
    if (db != null) {
      await db.insert(
        'menu_items',
        {
          'id': menuItem.id,
          'categoryId': menuItem.categoryId,
          'name': menuItem.name,
          'description': menuItem.description,
          'price': menuItem.price,
          'imagePath': menuItem.imagePath,
          'isAvailable': menuItem.isAvailable ? 1 : 0,
          'isVeg': menuItem.isVeg ? 1 : 0,
          'preparationTime': menuItem.preparationTime,
          'lastSync': DateTime.now().millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  Future<List<MenuItemModel>> getMenuItems() async {
    if (kIsWeb) {
      // Web platform - return in-memory storage
      debugPrint('DatabaseService: Returning ${List.from(_webMenuItems).length} menu items from web storage');
      return List.from(_webMenuItems);
    }

    final db = await database;
    if (db == null) return [];

    final List<Map<String, dynamic>> maps = await db.query('menu_items');
    debugPrint('DatabaseService: Found ${maps.length} menu items in SQLite database');
    return List.generate(maps.length, (i) {
      return MenuItemModel(
        id: maps[i]['id'],
        categoryId: maps[i]['categoryId'],
        name: maps[i]['name'],
        description: maps[i]['description'],
        price: maps[i]['price'],
        imagePath: maps[i]['imagePath'],
        isAvailable: maps[i]['isAvailable'] == 1,
        isVeg: maps[i]['isVeg'] == 1,
        preparationTime: maps[i]['preparationTime'],
      );
    });
  }

  // Order operations
  Future<void> insertOrder(OrderModel order) async {
    if (kIsWeb) {
      // Web platform - use in-memory storage
      final existingIndex = _webOrders.indexWhere((o) => o.id == order.id);
      if (existingIndex >= 0) {
        _webOrders[existingIndex] = order;
      } else {
        _webOrders.add(order);
      }
      return;
    }

    final db = await database;
    if (db != null) {
      await db.insert(
        'orders',
        {
          'id': order.id,
          'orderNumber': order.orderNumber,
          'tableId': order.tableId,
          'tableName': order.tableName,
          'customerName': order.customerName,
          'customerPhone': order.customerPhone,
          'orderStatus': order.orderStatus,
          'orderType': order.orderType,
          'subtotal': order.subtotal,
          'taxAmount': order.taxAmount,
          'serviceCharge': order.serviceCharge,
          'totalAmount': order.totalAmount,
          'createdAt': order.createdAt.toIso8601String(),
          'lastSync': DateTime.now().millisecondsSinceEpoch,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );

      // Insert order items
      for (var item in order.items) {
        await db.insert(
          'order_items',
          {
            'id': item.id,
            'orderId': order.id,
            'menuItemId': item.menuItemId,
            'itemName': item.itemName,
            'quantity': item.quantity,
            'unitPrice': item.unitPrice,
            'totalPrice': item.totalPrice,
            'specialInstructions': item.specialInstructions,
            'status': item.status,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    }
  }

  Future<List<OrderModel>> getOrders() async {
    if (kIsWeb) {
      // Web platform - return in-memory storage
      return List.from(_webOrders);
    }

    final db = await database;
    if (db == null) return [];

    final List<Map<String, dynamic>> orderMaps = await db.query('orders');
    final List<OrderModel> orders = [];

    for (var orderMap in orderMaps) {
      final List<Map<String, dynamic>> itemMaps = await db.query(
        'order_items',
        where: 'orderId = ?',
        whereArgs: [orderMap['id']],
      );

      final items = itemMaps.map((itemMap) => OrderItemModel(
        id: itemMap['id'],
        menuItemId: itemMap['menuItemId'],
        itemName: itemMap['itemName'],
        quantity: itemMap['quantity'],
        unitPrice: itemMap['unitPrice'],
        totalPrice: itemMap['totalPrice'],
        specialInstructions: itemMap['specialInstructions'],
        status: itemMap['status'],
      )).toList();

      orders.add(OrderModel(
        id: orderMap['id'],
        orderNumber: orderMap['orderNumber'],
        tableId: orderMap['tableId'],
        tableName: orderMap['tableName'],
        customerName: orderMap['customerName'],
        customerPhone: orderMap['customerPhone'],
        orderStatus: orderMap['orderStatus'],
        orderType: orderMap['orderType'],
        subtotal: orderMap['subtotal'],
        taxAmount: orderMap['taxAmount'],
        serviceCharge: orderMap['serviceCharge'],
        totalAmount: orderMap['totalAmount'],
        items: items,
        createdAt: DateTime.parse(orderMap['createdAt']),
      ));
    }

    return orders;
  }

  // Sync queue operations
  Future<void> addToSyncQueue(String entityType, String entityId, String operation, Map<String, dynamic> payload) async {
    if (kIsWeb) {
      // Web platform - use in-memory storage
      _webSyncQueue.add({
        'id': DateTime.now().millisecondsSinceEpoch,
        'entityType': entityType,
        'entityId': entityId,
        'operation': operation,
        'payload': payload.toString(),
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      });
      return;
    }

    final db = await database;
    if (db != null) {
      await db.insert('sync_queue', {
        'entityType': entityType,
        'entityId': entityId,
        'operation': operation,
        'payload': payload.toString(),
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      });
    }
  }

  Future<List<Map<String, dynamic>>> getSyncQueue() async {
    if (kIsWeb) {
      // Web platform - return in-memory storage
      return List.from(_webSyncQueue);
    }

    final db = await database;
    if (db == null) return [];

    return await db.query('sync_queue', orderBy: 'createdAt ASC');
  }

  Future<void> removeFromSyncQueue(int id) async {
    if (kIsWeb) {
      // Web platform - remove from in-memory storage
      _webSyncQueue.removeWhere((item) => item['id'] == id);
      return;
    }

    final db = await database;
    if (db != null) {
      await db.delete('sync_queue', where: 'id = ?', whereArgs: [id]);
    }
  }

  Future<void> clearSyncQueue() async {
    if (kIsWeb) {
      // Web platform - clear in-memory storage
      _webSyncQueue.clear();
      return;
    }

    final db = await database;
    if (db != null) {
      await db.delete('sync_queue');
    }
  }
}