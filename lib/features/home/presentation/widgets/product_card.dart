import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_shopppe/core/theme/app_colors.dart';  
import 'package:flutter_shopppe/features/home/data/models/product_model.dart';
import 'package:flutter_shopppe/features/home/data/models/favorites_model.dart';
import 'package:flutter_shopppe/features/home/data/models/notifications_model.dart';
import 'package:flutter_shopppe/features/home/presentation/pages/product_details_page.dart';

class ProductCard extends StatefulWidget {
  final ProductModel product;
  final VoidCallback? onTap;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  late FavoritesModel _favoritesModel;
  late NotificationsModel _notificationsModel;
  late bool _isFavorite;

  @override
  void initState() {
    super.initState();
    _favoritesModel = FavoritesModel();
    _isFavorite = _favoritesModel.isFavorite(widget.product.id);
    _favoritesModel.addListener(_onFavoritesUpdated);
    
    _notificationsModel = NotificationsModel();
  }

  void _onFavoritesUpdated() {
    setState(() {
      _isFavorite = _favoritesModel.isFavorite(widget.product.id);
    });
  }

  void _toggleFavorite() {
    final wasAdded = _isFavorite; // حفظ الحالة القديمة
    _favoritesModel.toggleFavorite(widget.product);
    
    // إشعار عند إضافة/إزالة من المفضلة
    if (!wasAdded) { // إذا لم يكن موجوداً قبل = إضافة
      _notificationsModel.addNotification(
        title: 'تمت الإضافة للمفضلة ❤️',
        message: '${widget.product.title} تمت إضافته للمفضلة',
        icon: 'message',
      );
    } else { // كان موجوداً = إزالة
      _notificationsModel.addNotification(
        title: 'تمت الإزالة من المفضلة',
        message: '${widget.product.title} تمت إزالته من المفضلة',
        icon: 'message',
      );
    }
  }

  @override
  void dispose() {
    _favoritesModel.removeListener(_onFavoritesUpdated);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailsPage(product: widget.product),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? Colors.grey.shade900 : Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: isDark ? Colors.grey.shade700 : Colors.grey.shade100, width: 0.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12.r,
              offset: const Offset(0, 2),
              spreadRadius: 0,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Image
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
                  child: CachedNetworkImage(
                    imageUrl: widget.product.thumbnail,
                    height: 150.h,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      height: 150.h,
                      color: Colors.grey.shade100,
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      height: 150.h,
                      color: Colors.grey.shade100,
                      child: Icon(Icons.image_not_supported_outlined, 
                        color: Colors.grey.shade400),
                    ),
                  ),
                ),
                // Discount Badge
                if (widget.product.discountPercentage > 0)
                  Positioned(
                    top: 8.h,
                    right: 8.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(8.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.red.withValues(alpha: 0.3),
                            blurRadius: 8.r,
                          ),
                        ],
                      ),
                      child: Text(
                        '-${widget.product.discountPercentage.toInt()}%',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                // Favorite Button
                Positioned(
                  top: 8.h,
                  left: 8.w,
                  child: GestureDetector(
                    onTap: _toggleFavorite,
                    child: Container(
                      width: 32.w,
                      height: 32.h,
                      decoration: BoxDecoration(
                        color: Theme.of(context).brightness == Brightness.dark ? Colors.grey.shade800 : Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 8.r,
                          ),
                        ],
                      ),
                      child: Icon(
                        _isFavorite ? Icons.favorite : Icons.favorite_border,
                        size: 16.sp,
                        color: _isFavorite ? AppColors.error : AppColors.error,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Product Info
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(12.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      widget.product.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.getTextPrimaryColor(context),
                        height: 1.3,
                      ),
                    ),
                    SizedBox(height: 5.h),

                    // Rating
                    Row(
                      children: [
                        Icon(Icons.star, color: Colors.amber, size: 14.sp),
                        SizedBox(width: 3.w),
                        Text(
                          widget.product.rating.toStringAsFixed(1),
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: AppColors.getTextSecondaryColor(context),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6.h),

                    // Price
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'EGP ${widget.product.price.toStringAsFixed(0)}',
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontWeight: FontWeight.bold,
                              color: AppColors.getTextPrimaryColor(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (widget.product.discountPercentage > 0)
                      Text(
                        'EGP ${(widget.product.price / (1 - widget.product.discountPercentage / 100)).toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: AppColors.getTextTertiaryColor(context),
                          decoration: TextDecoration.lineThrough,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}