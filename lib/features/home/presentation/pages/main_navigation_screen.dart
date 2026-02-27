import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter_shopppe/core/theme/app_colors.dart';
import 'package:flutter_shopppe/core/localization/app_localizations.dart';
import 'package:flutter_shopppe/features/home/presentation/pages/home_page.dart';
import 'package:flutter_shopppe/features/home/presentation/pages/categories_page.dart';
import 'package:flutter_shopppe/features/home/presentation/pages/favorites_page.dart';
import 'package:flutter_shopppe/features/home/presentation/pages/cart_page.dart';
import 'package:flutter_shopppe/features/home/presentation/pages/account_page.dart';
import 'package:flutter_shopppe/features/home/data/models/cart_model.dart';
import 'package:flutter_shopppe/features/home/data/models/favorites_model.dart';

class MainNavigationScreen extends StatefulWidget {
  static final GlobalKey<_MainNavigationScreenState> navigationKey = 
      GlobalKey<_MainNavigationScreenState>();

  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 2; // الهوم في المنتصف (index 2)
  late CartModel _cartModel;
  late FavoritesModel _favoritesModel;

  void goToHome() {
    setState(() {
      _currentIndex = 2; // الهوم في index 2 الآن
    });
  }

  @override
  void initState() {
    super.initState();
    _cartModel = CartModel();
    _cartModel.addListener(_onCartUpdated);
    _favoritesModel = FavoritesModel();
    _favoritesModel.addListener(_onFavoritesUpdated);
  }

  void _onCartUpdated() {
    setState(() {});
  }

  void _onFavoritesUpdated() {
    setState(() {});
  }

  @override
  void dispose() {
    _cartModel.removeListener(_onCartUpdated);
    _favoritesModel.removeListener(_onFavoritesUpdated);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      const CategoriesPage(),
      const FavoritesPage(),
      const HomePage(),
      const CartPage(),
      const AccountPage(),
    ];

    return Directionality(
      textDirection: AppLocalizations.isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Stack(
        children: [
          Scaffold(
            body: IndexedStack(
              index: _currentIndex,
              children: pages,
            ),
            bottomNavigationBar: CurvedNavigationBar(
              index: _currentIndex,
              height: 60.h,
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              backgroundColor: Colors.transparent,
              color: AppColors.primary,
              animationDuration: const Duration(milliseconds: 300),
              animationCurve: Curves.easeInOut,
              items: [
                Icon(
                  _currentIndex == 0 ? Icons.category : Icons.category_outlined,
                  size: 28.sp,
                  color: Colors.white,
                ),
                // المفضلة مع Badge
                Stack(
                  alignment: Alignment.topRight,
                  children: [
                    Icon(
                      _currentIndex == 1 ? Icons.favorite : Icons.favorite_outline,
                      size: 28.sp,
                      color: Colors.white,
                    ),
                    if (_favoritesModel.count > 0)
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(20.r),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.error.withValues(alpha: 0.3),
                              blurRadius: 4.r,
                            ),
                          ],
                        ),
                        child: Text(
                          '${_favoritesModel.count}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                Icon(
                  _currentIndex == 2 ? Icons.home : Icons.home_outlined,
                  size: 28.sp,
                  color: Colors.white,
                ),
                // السلة مع Badge
                Stack(
                  alignment: Alignment.topRight,
                  children: [
                    Icon(
                      _currentIndex == 3 ? Icons.shopping_cart : Icons.shopping_cart_outlined,
                      size: 28.sp,
                      color: Colors.white,
                    ),
                    if (_cartModel.itemCount > 0)
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(20.r),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.error.withValues(alpha: 0.3),
                              blurRadius: 4.r,
                            ),
                          ],
                        ),
                        child: Text(
                          '${_cartModel.itemCount}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                Icon(
                  _currentIndex == 4 ? Icons.person : Icons.person_outlined,
                  size: 28.sp,
                  color: Colors.white,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
