import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_shopppe/core/theme/app_colors.dart';
import 'package:flutter_shopppe/features/home/presentation/widgets/category_item.dart';
import 'package:flutter_shopppe/features/home/presentation/pages/category_products_page.dart';

class ViewAllCategoriesPage extends StatelessWidget {
  const ViewAllCategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final categories = [
      {'name': 'إلكترونيات', 'slug': 'electronics', 'icon': Icons.phone_android},
      {'name': 'أزياء', 'slug': 'fragrances', 'icon': Icons.checkroom},
      {'name': 'منزل', 'slug': 'furniture', 'icon': Icons.home},
      {'name': 'رياضة', 'slug': 'sports-accessories', 'icon': Icons.sports_basketball},
      {'name': 'كتب', 'slug': 'books', 'icon': Icons.menu_book},
      {'name': 'أثاث', 'slug': 'home-decoration', 'icon': Icons.chair},
      {'name': 'ألعاب', 'slug': 'toys', 'icon': Icons.videogame_asset},
      {'name': 'جمال', 'slug': 'beauty', 'icon': Icons.spa},
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'جميع الفئات',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 16.w,
            mainAxisSpacing: 16.h,
            childAspectRatio: 0.85,
          ),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];
            return CategoryItem(
              name: category['name'] as String,
              slug: category['slug'] as String,
              icon: category['icon'] as IconData,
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
            );
          },
        ),
      ),
    );
  }
}
