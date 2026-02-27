import 'package:flutter_shopppe/features/home/data/models/product_model.dart';
import 'package:flutter_shopppe/core/database/hive_service.dart';

typedef FavoritesUpdateCallback = void Function();

class FavoritesModel {
  static final FavoritesModel _instance = FavoritesModel._internal();
  final HiveService _hiveService = HiveService();

  factory FavoritesModel() {
    return _instance;
  }

  FavoritesModel._internal();

  final List<ProductModel> _favorites = [];
  final List<FavoritesUpdateCallback> _listeners = [];

  List<ProductModel> get favorites => _favorites;

  int get count => _favorites.length;

  void addListener(FavoritesUpdateCallback callback) {
    _listeners.add(callback);
  }

  void removeListener(FavoritesUpdateCallback callback) {
    _listeners.remove(callback);
  }

  void _notifyListeners() {
    for (var listener in _listeners) {
      listener();
    }
  }

  /// تحميل المفضلة من Hive
  Future<void> loadFromHive() async {
    try {
      print('🔍 بدء تحميل المفضلة من Hive...');
      final favoritesJson = _hiveService.getFavorites();
      print('📊 البيانات المحملة: $favoritesJson');
      
      _favorites.clear();
      for (var json in favoritesJson) {
        // تحويل آمن من Map<dynamic, dynamic> إلى Map<String, dynamic>
        final safeJson = Map<String, dynamic>.from(json);
        _favorites.add(ProductModel.fromJson(safeJson));
      }
      _notifyListeners();
      print('✅ تم تحميل المفضلة من Hive: ${_favorites.length} منتجات');
    } catch (e) {
      print('❌ خطأ في تحميل المفضلة: $e');
      print('📍 Stack trace: ${StackTrace.current}');
    }
  }

  /// حفظ المفضلة (بيانات المنتج الكاملة)
  Future<void> _saveToHive() async {
    try {
      final favoritesJson = _favorites.map((product) => product.toJson()).toList();
      print('🔄 بدء حفظ المفضلة: ${favoritesJson.length} منتج');
      print('📊 البيانات: $favoritesJson');
      
      await _hiveService.saveFavorites(favoritesJson);
      print('✅ تم حفظ المفضلة بنجاح في Hive');
    } catch (e) {
      print('❌ خطأ في حفظ المفضلة: $e');
      print('📍 Stack trace: ${StackTrace.current}');
    }
  }

  void addFavorite(ProductModel product) {
    print('❤️ محاولة إضافة منتج للمفضلة: ${product.id} - ${product.title}');
    
    if (!_favorites.any((item) => item.id == product.id)) {
      _favorites.add(product);
      print('✅ تم إضافة المنتج للمفضلة (عدد المفضلات: ${_favorites.length})');
      _notifyListeners();
      _saveToHiveAsync(); // حفظ تلقائياً
    } else {
      print('⚠️ المنتج موجود بالفعل في المفضلة');
    }
  }

  void removeFavorite(int productId) {
    _favorites.removeWhere((item) => item.id == productId);
    _notifyListeners();
    _saveToHiveAsync(); // حفظ تلقائياً
  }

  void toggleFavorite(ProductModel product) {
    if (isFavorite(product.id)) {
      removeFavorite(product.id);
    } else {
      addFavorite(product);
    }
  }

  bool isFavorite(int productId) {
    return _favorites.any((item) => item.id == productId);
  }

  void clearFavorites() {
    _favorites.clear();
    _notifyListeners();
    _saveToHiveAsync(); // حفظ تلقائياً
  }

  /// حفظ المفضلة في الخلفية (بدون استدعاء await)
  void _saveToHiveAsync() {
    _saveToHive();
  }
}
