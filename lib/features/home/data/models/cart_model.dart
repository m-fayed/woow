import 'package:flutter_shopppe/features/home/data/models/product_model.dart';
import 'package:flutter_shopppe/core/database/hive_service.dart';

typedef CartUpdateCallback = void Function();

class CartItem {
  final ProductModel product;
  final int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  CartItem copyWith({int? quantity}) {
    return CartItem(
      product: product,
      quantity: quantity ?? this.quantity,
    );
  }

  double get totalPrice => product.price * quantity;

  /// تحويل إلى JSON لحفظ في Hive
  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'quantity': quantity,
    };
  }

  /// إنشاء من JSON
  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      product: ProductModel.fromJson(Map<String, dynamic>.from(json['product'] as Map)),
      quantity: json['quantity'] as int,
    );
  }
}

class CartModel {
  static final CartModel _instance = CartModel._internal();
  final HiveService _hiveService = HiveService();

  factory CartModel() {
    return _instance;
  }

  CartModel._internal();

  final List<CartItem> _items = [];
  final List<CartUpdateCallback> _listeners = [];

  List<CartItem> get items => _items;

  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get totalPrice => _items.fold(0, (sum, item) => sum + item.totalPrice);
  
  double get total => totalPrice; // alias for OrdersModel

  void addListener(CartUpdateCallback callback) {
    _listeners.add(callback);
  }

  void removeListener(CartUpdateCallback callback) {
    _listeners.remove(callback);
  }

  void _notifyListeners() {
    for (var listener in _listeners) {
      listener();
    }
  }

  /// تحميل السلة من Hive
  Future<void> loadFromHive() async {
    try {
      final cartJson = _hiveService.getCart();
      _items.clear();
      for (var item in cartJson) {
        // تحويل آمن من Map<dynamic, dynamic> إلى Map<String, dynamic>
        final safeJson = Map<String, dynamic>.from(item);
        _items.add(CartItem.fromJson(safeJson));
      }
      _notifyListeners();
      print('✅ تم تحميل السلة من Hive: ${_items.length} منتجات');
    } catch (e) {
      print('❌ خطأ في تحميل السلة: $e');
      print('📍 Stack trace: ${StackTrace.current}');
    }
  }

  /// حفظ السلة في Hive
  Future<void> _saveToHive() async {
    try {
      final cartJson = _items.map((item) => item.toJson()).toList();
      await _hiveService.saveCart(cartJson);
    } catch (e) {
      print('❌ خطأ في حفظ السلة: $e');
    }
  }

  void addToCart(ProductModel product) {
    final existingIndex = _items.indexWhere((item) => item.product.id == product.id);

    if (existingIndex >= 0) {
      // المنتج موجود بالفعل، زيادة الكمية
      final existingItem = _items[existingIndex];
      _items[existingIndex] = existingItem.copyWith(
        quantity: existingItem.quantity + 1,
      );
    } else {
      // منتج جديد
      _items.add(CartItem(product: product));
    }
    _notifyListeners();
    _saveToHive(); // حفظ تلقائياً
  }

  void removeFromCart(int productId) {
    _items.removeWhere((item) => item.product.id == productId);
    _notifyListeners();
    _saveToHive(); // حفظ تلقائياً
  }

  void updateQuantity(int productId, int quantity) {
    final index = _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else {
        final item = _items[index];
        _items[index] = item.copyWith(quantity: quantity);
      }
    }
    _notifyListeners();
    _saveToHive(); // حفظ تلقائياً
  }

  void clearCart() {
    _items.clear();
    _notifyListeners();
    _saveToHive(); // حفظ تلقائياً
  }

  CartItem? getCartItem(int productId) {
    try {
      return _items.firstWhere((item) => item.product.id == productId);
    } catch (e) {
      return null;
    }
  }
}
