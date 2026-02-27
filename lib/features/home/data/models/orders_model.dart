import 'package:flutter/material.dart';
import 'package:flutter_shopppe/features/home/data/models/product_model.dart';
import 'package:flutter_shopppe/core/database/hive_service.dart';

class OrderItem {
  final ProductModel product;
  final int quantity;
  final double price;

  OrderItem({
    required this.product,
    required this.quantity,
    required this.price,
  });

  double get totalPrice => price * quantity;

  /// تحويل إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'quantity': quantity,
      'price': price,
    };
  }

  /// إنشاء من JSON
  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      product: ProductModel.fromJson(Map<String, dynamic>.from(json['product'] as Map)),
      quantity: json['quantity'] as int,
      price: (json['price'] as num).toDouble(),
    );
  }
}

class Order {
  final String orderId;
  final DateTime date;
  final List<OrderItem> items;
  final double total;
  final String status;
  final String paymentMethod;
  final String address;

  Order({
    required this.orderId,
    required this.date,
    required this.items,
    required this.total,
    required this.status,
    required this.paymentMethod,
    required this.address,
  });

  int get itemCount => items.fold(0, (sum, item) => sum + item.quantity);

  /// تحويل إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'date': date.toIso8601String(),
      'items': items.map((item) => item.toJson()).toList(),
      'total': total,
      'status': status,
      'paymentMethod': paymentMethod,
      'address': address,
    };
  }

  /// إنشاء من JSON
  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      orderId: json['orderId'] as String,
      date: DateTime.parse(json['date'] as String),
      items: List<OrderItem>.from(
        (json['items'] as List).map((item) {
          // تحويل آمن من Map<dynamic, dynamic> إلى Map<String, dynamic>
          final safeItem = Map<String, dynamic>.from(item as Map);
          return OrderItem.fromJson(safeItem);
        })
      ),
      total: (json['total'] as num).toDouble(),
      status: json['status'] as String,
      paymentMethod: json['paymentMethod'] as String,
      address: json['address'] as String,
    );
  }
}

class OrdersModel extends ChangeNotifier {
  static final OrdersModel _instance = OrdersModel._internal();
  final HiveService _hiveService = HiveService();

  factory OrdersModel() {
    return _instance;
  }

  OrdersModel._internal();

  final List<Order> _orders = [];

  List<Order> get orders => List.unmodifiable(_orders);

  Future<void> addOrder(Order order) async {
    _orders.insert(0, order); // أضف في البداية (أحدث أول)
    await _saveOrdersToHive();
    notifyListeners();
  }

  void clearOrders() {
    _orders.clear();
    notifyListeners();
  }

  int get totalOrders => _orders.length;

  double get totalSpent => _orders.fold(0, (sum, order) => sum + order.total);

  /// تحميل الطلبات من Hive
  Future<void> loadFromHive() async {
    try {
      final ordersJson = _hiveService.getOrders();
      
      _orders.clear();
      for (var json in ordersJson) {
        // تحويل آمن من Map<dynamic, dynamic> إلى Map<String, dynamic>
        final safeJson = Map<String, dynamic>.from(json);
        _orders.add(Order.fromJson(safeJson));
      }
      
      notifyListeners();
      print('✅ تم تحميل ${_orders.length} طلب من Hive');
    } catch (e) {
      print('❌ خطأ في تحميل الطلبات: $e');
      print('📍 Stack trace: ${StackTrace.current}');
    }
  }

  /// حفظ الطلبات في Hive
  Future<void> _saveOrdersToHive() async {
    try {
      final ordersJson = _orders.map((order) => order.toJson()).toList();
      await _hiveService.saveOrders(ordersJson);
    } catch (e) {
      print('❌ خطأ في حفظ الطلبات: $e');
    }
  }
}
