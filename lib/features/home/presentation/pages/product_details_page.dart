import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_shopppe/core/theme/app_colors.dart';
import 'package:flutter_shopppe/features/home/data/models/product_model.dart';
import 'package:flutter_shopppe/features/home/data/models/cart_model.dart';
import 'package:flutter_shopppe/features/home/data/models/favorites_model.dart';
import 'package:flutter_shopppe/features/home/data/models/notifications_model.dart';

class ProductDetailsPage extends StatefulWidget {
  final ProductModel product;

  const ProductDetailsPage({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  late CartModel _cartModel;
  late FavoritesModel _favoritesModel;
  late NotificationsModel _notificationsModel;
  int _quantity = 1;
  int _currentImageIndex = 0;
  late bool _isFavorite;

  @override
  void initState() {
    super.initState();
    _cartModel = CartModel();
    _cartModel.addListener(_onCartUpdated);
    
    _favoritesModel = FavoritesModel();
    _isFavorite = _favoritesModel.isFavorite(widget.product.id);
    
    _notificationsModel = NotificationsModel();
    
    final cartItem = _cartModel.getCartItem(widget.product.id);
    if (cartItem != null) {
      _quantity = cartItem.quantity;
    }
  }

  void _onCartUpdated() {
    setState(() {});
  }
  
  void _toggleFavorite() {
    final wasAdded = _isFavorite; // حفظ الحالة القديمة
    
    setState(() {
      _favoritesModel.toggleFavorite(widget.product);
      _isFavorite = _favoritesModel.isFavorite(widget.product.id);
    });
    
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
    _cartModel.removeListener(_onCartUpdated);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'تفاصيل المنتج',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? AppColors.error : Colors.grey,
              size: 24.sp,
            ),
            onPressed: _toggleFavorite,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // صورة المنتج
            Container(
              height: 300.h,
              width: double.infinity,
              color: Colors.grey[200],
              child: Column(
                children: [
                  Expanded(
                    child: Image.network(
                      widget.product.images.isNotEmpty
                          ? widget.product.images[_currentImageIndex]
                          : widget.product.thumbnail,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(
                          Icons.image_not_supported,
                          size: 100.sp,
                          color: Colors.grey,
                        );
                      },
                    ),
                  ),
                  if (widget.product.images.length > 1)
                    SizedBox(
                      height: 60.h,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: widget.product.images.length,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () {
                              setState(() => _currentImageIndex = index);
                            },
                            child: Container(
                              width: 50.w,
                              height: 50.h,
                              margin: EdgeInsets.all(8.w),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: _currentImageIndex == index
                                      ? Colors.blue
                                      : Colors.grey,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Image.network(
                                widget.product.images[index],
                                fit: BoxFit.cover,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),

            SizedBox(height: 16.h),

            // معلومات المنتج
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // الاسم والسعر
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.product.title,
                          style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 8.h),

                  // التقييم
                  Row(
                    children: [
                      Icon(Icons.star, color: Colors.amber, size: 20.sp),
                      SizedBox(width: 4.w),
                      Text(
                        '${widget.product.rating}',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      Text(
                        '(${widget.product.stock} متوفر)',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 12.h),

                  // السعر والخصم
                  Row(
                    children: [
                      Text(
                        'EGP ${widget.product.price.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      if (widget.product.discountPercentage > 0)
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.w,
                            vertical: 4.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.error,
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                          child: Text(
                            '-${widget.product.discountPercentage.toStringAsFixed(0)}%',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),

                  SizedBox(height: 16.h),

                  // الوصف
                  Text(
                    'الوصف',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    widget.product.description,
                    style: TextStyle(
                      fontSize: 13.sp,
                      color: Colors.grey[700],
                      height: 1.5,
                    ),
                  ),

                  SizedBox(height: 16.h),

                  // الماركة
                  if (widget.product.brand != null && widget.product.brand!.isNotEmpty)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'الماركة',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          widget.product.brand!,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: Colors.grey[700],
                          ),
                        ),
                        SizedBox(height: 16.h),
                      ],
                    ),

                  // كمية المنتج
                  Text(
                    'الكمية',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove),
                              onPressed: _quantity > 1
                                  ? () {
                                      setState(() => _quantity--);
                                    }
                                  : null,
                              iconSize: 20.sp,
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: Text(
                                '$_quantity',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add),
                              onPressed: _quantity < widget.product.stock
                                  ? () {
                                      setState(() => _quantity++);
                                    }
                                  : null,
                              iconSize: 20.sp,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 24.h),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.all(16.w),
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                onPressed: () {
                  for (int i = 0; i < _quantity; i++) {
                    _cartModel.addToCart(widget.product);
                  }
                  
                  // إشعار عند إضافة للسلة
                  _notificationsModel.addNotification(
                    title: 'تمت الإضافة للسلة 🛒',
                    message: '${widget.product.title} ($_quantity) تمت إضافته للسلة',
                    icon: 'order',
                  );
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('تمت إضافة $_quantity منتج إلى السلة'),
                      backgroundColor: AppColors.success,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                  setState(() {});
                },
                child: Text(
                  'أضف إلى السلة',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Container(
              decoration: BoxDecoration(
                border: Border.all(
                  color: _isFavorite ? AppColors.error : Colors.grey.shade300,
                  width: _isFavorite ? 2 : 1,
                ),
                color: _isFavorite ? AppColors.error.withValues(alpha: 0.1) : Colors.transparent,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: IconButton(
                icon: Icon(
                  _isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: _isFavorite ? AppColors.error : Colors.grey,
                  size: 24.sp,
                ),
                onPressed: _toggleFavorite,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
