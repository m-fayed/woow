import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_shopppe/core/constants/app_constants.dart';
import 'package:flutter_shopppe/core/di/injection.dart';
import 'package:flutter_shopppe/core/theme/app_colors.dart';
import 'package:flutter_shopppe/features/home/data/datasources/home_api_service.dart';
import 'package:flutter_shopppe/features/home/data/models/product_model.dart';
import 'package:flutter_shopppe/features/home/data/models/cart_model.dart';
import 'package:flutter_shopppe/features/home/data/models/notifications_model.dart';
import 'package:flutter_shopppe/features/home/data/models/language_model.dart';
import 'package:flutter_shopppe/features/home/presentation/pages/cart_page.dart';
import 'package:flutter_shopppe/features/home/presentation/pages/notifications_page.dart';
import 'package:flutter_shopppe/features/home/presentation/widgets/search_bar_widget.dart';
import 'package:flutter_shopppe/features/home/presentation/widgets/section_header.dart';
import 'package:flutter_shopppe/features/home/presentation/widgets/category_item.dart';
import 'package:flutter_shopppe/features/home/presentation/widgets/product_card.dart';
import 'package:flutter_shopppe/features/home/presentation/pages/view_all_categories_page.dart';
import 'package:flutter_shopppe/features/home/presentation/pages/view_all_products_page.dart';
import 'package:flutter_shopppe/features/home/presentation/pages/category_products_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _apiService = getIt<HomeApiService>();
  late CartModel _cartModel;
  late NotificationsModel _notificationsModel;
  late LanguageModel _languageModel;
  List<ProductModel> _products = [];
  List<ProductModel> _filteredProducts = [];
  bool _isLoading = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cartModel = CartModel();
    _cartModel.addListener(_onCartUpdated);
    
    _notificationsModel = NotificationsModel();
    _notificationsModel.addListener(_onNotificationsUpdated);
    
    _languageModel = LanguageModel();
    _languageModel.addListener(_onLanguageChanged);
    
    _loadProducts();
    _addSampleNotifications();
  }

  void _onCartUpdated() {
    setState(() {});
  }

  void _onLanguageChanged() {
    setState(() {});
  }

  void _onNotificationsUpdated() {
    setState(() {});
  }

  void _addSampleNotifications() {
    // إضافة بعض الإشعارات التجريبية
    Future.delayed(const Duration(seconds: 2), () {
      _notificationsModel.addNotification(
        title: 'مرحبا بك في woow',
        message: 'اكتسف أفضل المنتجات مع عروض حصرية',
        icon: 'message',
      );
    });
    
    Future.delayed(const Duration(seconds: 5), () {
      _notificationsModel.addNotification(
        title: 'عرض محدود',
        message: 'احصل على خصم 50% على المنتجات المختارة',
        icon: 'discount',
      );
    });
  }

  void _filterProducts(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredProducts = _products;
      } else {
        _filteredProducts = _products.where((product) {
          final titleMatch = product.title.toLowerCase().contains(query.toLowerCase());
          final descriptionMatch = product.description.toLowerCase().contains(query.toLowerCase());
          final categoryMatch = product.category.toLowerCase().contains(query.toLowerCase());
          return titleMatch || descriptionMatch || categoryMatch;
        }).toList();
      }
    });
  }

  @override
  void dispose() {
    _cartModel.removeListener(_onCartUpdated);
    _notificationsModel.removeListener(_onNotificationsUpdated);
    _languageModel.removeListener(_onLanguageChanged);
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);
    try {
      final response = await _apiService.getProducts(limit: 20);
      setState(() {
        _products = response.products;
        _filteredProducts = _products;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.5,
        surfaceTintColor: Colors.transparent,
        title: Text(
          AppStrings.appName,
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.getTextPrimaryColor(context),
          ),
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: Icon(
                  Icons.shopping_cart_outlined,
                  size: 24.sp,
                  color: AppColors.getTextPrimaryColor(context),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CartPage(),
                    ),
                  );
                },
              ),
              if (_cartModel.itemCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.error.withValues(alpha: 0.3),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Text(
                      '${_cartModel.itemCount}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
          Stack(
            children: [
              IconButton(
                icon: Icon(
                  Icons.notifications_outlined,
                  size: 24.sp,
                  color: AppColors.getTextPrimaryColor(context),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const NotificationsPage(),
                    ),
                  );
                },
              ),
              if (_notificationsModel.unreadCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: AppColors.error,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.error.withValues(alpha: 0.3),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 18,
                      minHeight: 18,
                    ),
                    child: Text(
                      '${_notificationsModel.unreadCount}',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadProducts,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 8.h),
                    // Search Bar
                    SearchBarWidget(
                      controller: _searchController,
                      onChanged: _filterProducts,
                    ),

                    SizedBox(height: 8.h),

                    // Categories
                    SectionHeader(
                      title: 'الفئات',
                      onViewAllTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ViewAllCategoriesPage(),
                          ),
                        );
                      },
                    ),
                    SizedBox(
                      height: 120.h,
                      child: ListView(
                        scrollDirection: Axis.horizontal,
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        children: [
                          CategoryItem(
                            name: 'إلكترونيات',
                            slug: 'electronics',
                            icon: Icons.phone_android,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const CategoryProductsPage(
                                    categoryName: 'إلكترونيات',
                                    categorySlug: 'electronics',
                                  ),
                                ),
                              );
                            },
                          ),
                          SizedBox(width: 12.w),
                          CategoryItem(
                            name: 'أزياء',
                            slug: 'fragrances',
                            icon: Icons.checkroom,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const CategoryProductsPage(
                                    categoryName: 'أزياء',
                                    categorySlug: 'fragrances',
                                  ),
                                ),
                              );
                            },
                          ),
                          SizedBox(width: 12.w),
                          CategoryItem(
                            name: 'منزل',
                            slug: 'furniture',
                            icon: Icons.home,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const CategoryProductsPage(
                                    categoryName: 'منزل',
                                    categorySlug: 'furniture',
                                  ),
                                ),
                              );
                            },
                          ),
                          SizedBox(width: 12.w),
                          CategoryItem(
                            name: 'رياضة',
                            slug: 'sports-accessories',
                            icon: Icons.sports_basketball,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const CategoryProductsPage(
                                    categoryName: 'رياضة',
                                    categorySlug: 'sports-accessories',
                                  ),
                                ),
                              );
                            },
                          ),
                          SizedBox(width: 12.w),
                          CategoryItem(
                            name: 'كتب',
                            slug: 'books',
                            icon: Icons.menu_book,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const CategoryProductsPage(
                                    categoryName: 'كتب',
                                    categorySlug: 'books',
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 20.h),

                    // Flash Sales
                    SectionHeader(
                      title: AppStrings.flashSales,
                      onViewAllTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ViewAllProductsPage(
                              title: 'عروض مميزة',
                            ),
                          ),
                        );
                      },
                    ),
                    SizedBox(
                      height: 280.h,
                      child: _filteredProducts.isEmpty
                          ? Center(
                              child: Text(
                                'لا توجد منتجات',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            )
                          : ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              itemCount: _filteredProducts.take(5).length,
                              itemBuilder: (context, index) {
                                final product = _filteredProducts[index];
                                return Container(
                                  width: 180.w,
                                  margin: EdgeInsets.only(right: 12.w),
                                  child: ProductCard(
                                    product: product,
                                  ),
                                );
                              },
                            ),
                    ),

                    SizedBox(height: 24.h),

                    // Recommended Products
                    SectionHeader(
                      title: AppStrings.recommendedForYou,
                      onViewAllTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const ViewAllProductsPage(
                              title: 'المنتجات الموصى بها',
                            ),
                          ),
                        );
                      },
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: _filteredProducts.isEmpty
                          ? Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 40.h),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.search_off,
                                      size: 48.sp,
                                      color: Colors.grey.shade300,
                                    ),
                                    SizedBox(height: 16.h),
                                    Text(
                                      'لا توجد منتجات تطابق بحثك',
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        color: AppColors.textTertiary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.65,
                                crossAxisSpacing: 12.w,
                                mainAxisSpacing: 16.h,
                              ),
                              itemCount: _filteredProducts.length,
                              itemBuilder: (context, index) {
                                return ProductCard(
                                  product: _filteredProducts[index],
                                );
                              },
                            ),
                    ),

                    SizedBox(height: 24.h),
                  ],
                ),
              ),
            ),
    );
  }
}