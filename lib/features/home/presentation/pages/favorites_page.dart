import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_shopppe/core/theme/app_colors.dart';
import 'package:flutter_shopppe/features/home/data/models/favorites_model.dart';
import 'package:flutter_shopppe/features/home/presentation/widgets/product_card.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  late FavoritesModel _favoritesModel;

  @override
  void initState() {
    super.initState();
    _favoritesModel = FavoritesModel();
    _favoritesModel.addListener(_onFavoritesUpdated);
  }

  void _onFavoritesUpdated() {
    setState(() {});
  }

  @override
  void dispose() {
    _favoritesModel.removeListener(_onFavoritesUpdated);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.5,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'المفضلة',
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.getTextPrimaryColor(context),
          ),
        ),
      ),
      body: _favoritesModel.favorites.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_outline,
                    size: 64.sp,
                    color: Colors.grey.shade300,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'لا توجد منتجات مفضلة',
                    style: TextStyle(
                      fontSize: 18.sp,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'أضف منتجاتك المفضلة من متجرنا',
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            )
          : Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.65,
                  crossAxisSpacing: 12.w,
                  mainAxisSpacing: 16.h,
                ),
                itemCount: _favoritesModel.favorites.length,
                itemBuilder: (context, index) {
                  return ProductCard(
                    product: _favoritesModel.favorites[index],
                  );
                },
              ),
            ),
    );
  }
}
