import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_shopppe/core/constants/app_constants.dart';
import 'package:flutter_shopppe/features/home/presentation/pages/category_products_page.dart';

class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> categories = [
      {'name': 'إلكترونيات', 'slug': 'electronics', 'icon': Icons.phone_android, 'color': Colors.blue},
      {'name': 'أزياء', 'slug': 'fragrances', 'icon': Icons.checkroom, 'color': Colors.pink},
      {'name': 'منزل', 'slug': 'furniture', 'icon': Icons.home, 'color': Colors.orange},
      {'name': 'رياضة', 'slug': 'sports-accessories', 'icon': Icons.sports_basketball, 'color': Colors.green},
      {'name': 'كتب', 'slug': 'books', 'icon': Icons.menu_book, 'color': Colors.purple},
      {'name': 'أثاث', 'slug': 'home-decoration', 'icon': Icons.chair, 'color': Colors.brown},
      {'name': 'ألعاب', 'slug': 'toys', 'icon': Icons.videogame_asset, 'color': Colors.red},
      {'name': 'جمال', 'slug': 'beauty', 'icon': Icons.spa, 'color': Colors.cyan},
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'الفئات',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        elevation: 0,
      ),
      body: GridView.builder(
        padding: EdgeInsets.all(12.w),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1,
          crossAxisSpacing: 12.w,
          mainAxisSpacing: 12.h,
        ),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          return Container(
            decoration: BoxDecoration(
              color: (category['color'] as Color).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: (category['color'] as Color).withOpacity(0.3),
              ),
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => CategoryProductsPage(
                        categoryName: category['name'] as String,
                        categorySlug: category['slug'] as String,
                      ),
                    ),
                  );
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      category['icon'] as IconData,
                      size: 50.sp,
                      color: category['color'] as Color,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      category['name'] as String,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
