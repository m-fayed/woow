import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_shopppe/core/theme/app_colors.dart';
import 'package:flutter_shopppe/features/home/data/models/cart_model.dart';
import 'package:flutter_shopppe/features/home/data/models/notifications_model.dart';
import 'package:flutter_shopppe/features/home/data/models/orders_model.dart';

class CheckoutPage extends StatefulWidget {
  final CartModel cartModel;

  const CheckoutPage({
    super.key,
    required this.cartModel,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String? selectedAddress;
  String? selectedPaymentMethod = 'cash';
  final TextEditingController notesController = TextEditingController();
  
  late NotificationsModel _notificationsModel;
  late OrdersModel _ordersModel;
  
  // Visa card fields
  final TextEditingController cardNumberController = TextEditingController();
  final TextEditingController cardHolderController = TextEditingController();
  final TextEditingController expiryController = TextEditingController();
  final TextEditingController cvvController = TextEditingController();

  late List<Map<String, String>> addresses;

  @override
  void initState() {
    super.initState();
    addresses = [];
    _notificationsModel = NotificationsModel();
    _ordersModel = OrdersModel();
    
    // تحميل الطلبات المحفوظة من Hive
    _ordersModel.loadFromHive();
  }

  final List<Map<String, String>> paymentMethods = [
    {
      'id': 'cash',
      'title': 'عند الاستلام',
      'description': 'الدفع عند استقبال الطلب',
    },
    {
      'id': 'visa',
      'title': 'فيزا',
      'description': 'بطاقة ائتمان',
    },
  ];

  void _confirmOrder() {
    if (selectedAddress == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'يرجى اختيار عنوان التوصيل',
            style: TextStyle(fontSize: 14.sp),
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Validate visa card details if selected
    if (selectedPaymentMethod == 'visa') {
      if (cardNumberController.text.isEmpty ||
          cardHolderController.text.isEmpty ||
          expiryController.text.isEmpty ||
          cvvController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'يرجى ملء جميع بيانات الفيزا',
              style: TextStyle(fontSize: 14.sp),
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      // Validate card number length
      if (cardNumberController.text.replaceAll(' ', '').length != 16) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'رقم الكارت يجب أن يكون 16 رقم',
              style: TextStyle(fontSize: 14.sp),
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      // Validate CVV
      if (cvvController.text.length != 3) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'رمز الأمان يجب أن يكون 3 أرقام',
              style: TextStyle(fontSize: 14.sp),
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Icon(
          Icons.check_circle_outline,
          color: AppColors.success,
          size: 48.sp,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 8.h),
            Text(
              'تم استقبال طلبك بنجاح!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              'رقم الطلب: #${DateTime.now().millisecondsSinceEpoch.toString().substring(0, 6)}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13.sp,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                'سيتم توصيل طلبك خلال 2-3 أيام عمل',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.success,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              onPressed: () async {
                // إشعار عند تأكيد الطلب
                final orderNumber = DateTime.now().millisecondsSinceEpoch.toString().substring(0, 6);
                _notificationsModel.addNotification(
                  title: 'تم تأكيد طلبك ✅',
                  message: 'رقم الطلب: #$orderNumber - سيتم التوصيل خلال 2-3 أيام عمل',
                  icon: 'order',
                );
                
                // حفظ الطلب قبل مسح السلة
                await _saveOrder(orderNumber);
                
                // مسح السلة
                widget.cartModel.clearCart();
                // إغلاق Dialog والعودة للصفحة الرئيسية
                if (!mounted) return;
                Navigator.pop(context); // إغلاق Dialog
                Navigator.popUntil(context, (route) {
                  return route.isFirst; // العودة للصفحة الرئيسية الأولى
                });
              },
              child: Text(
                'حسناً',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddAddressDialog() {
    final titleController = TextEditingController();
    final addressController = TextEditingController();
    final phoneController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        title: Text(
          'إضافة عنوان جديد',
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(
                hintText: 'اسم العنوان (مثل: المنزل، العمل)',
                hintStyle: TextStyle(color: Colors.grey.shade400),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
              ),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: addressController,
              textDirection: TextDirection.rtl,
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'العنوان بالتفصيل',
                hintStyle: TextStyle(color: Colors.grey.shade400),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
              ),
            ),
            SizedBox(height: 12.h),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                hintText: 'رقم الهاتف',
                hintStyle: TextStyle(color: Colors.grey.shade400),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(color: Colors.grey.shade200),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'إلغاء',
              style: TextStyle(color: AppColors.error),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            onPressed: () {
              if (titleController.text.isEmpty || addressController.text.isEmpty || phoneController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('يرجى ملء جميع الحقول'),
                    backgroundColor: AppColors.error,
                  ),
                );
                return;
              }

              setState(() {
                final newAddress = {
                  'id': DateTime.now().toString(),
                  'title': titleController.text,
                  'address': addressController.text,
                  'phone': phoneController.text,
                };
                addresses.add(newAddress);
                selectedAddress = newAddress['id'];
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('تمت إضافة العنوان بنجاح'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            child: Text(
              'إضافة',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    notesController.dispose();
    cardNumberController.dispose();
    cardHolderController.dispose();
    expiryController.dispose();
    cvvController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.5,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'إتمام الطلب',
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ملخص الطلب
            Container(
              margin: EdgeInsets.all(16.w),
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8.r,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ملخص الطلب',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'عدد المنتجات:',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        '${widget.cartModel.itemCount}',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'سعر المنتجات:',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        'EGP ${widget.cartModel.totalPrice.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'رسوم التوصيل:',
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        'EGP 0.00',
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                  Divider(color: Colors.grey.shade200, height: 16.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'الإجمالي:',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'EGP ${widget.cartModel.totalPrice.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // اختيار العنوان
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'عنوان التوصيل',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  GestureDetector(
                    onTap: _showAddAddressDialog,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.add,
                            color: AppColors.primary,
                            size: 18.sp,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            'إضافة عنوان',
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: AppColors.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (addresses.isEmpty)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                child: Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 32.sp,
                          color: Colors.grey.shade400,
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'لم تقم بإضافة أي عنوان بعد',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ...addresses.map((address) {
              final isSelected = selectedAddress == address['id'];
              return Container(
                margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : Colors.grey.shade200,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      setState(() => selectedAddress = address['id']);
                    },
                    borderRadius: BorderRadius.circular(12.r),
                    child: Padding(
                      padding: EdgeInsets.all(14.w),
                      child: Row(
                        children: [
                          Container(
                            width: 24.w,
                            height: 24.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? AppColors.primary : Colors.grey.shade300,
                                width: 2,
                              ),
                              color: isSelected ? AppColors.primary : Colors.transparent,
                            ),
                            child: isSelected
                                ? Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 14.sp,
                                  )
                                : null,
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  address['title']!,
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                SizedBox(height: 4.h),
                                Text(
                                  address['address']!,
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),

            SizedBox(height: 12.h),

            // اختيار طريقة الدفع
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Text(
                'طريقة الدفع',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            ...paymentMethods.map((method) {
              final isSelected = selectedPaymentMethod == method['id'];
              return Container(
                margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : Colors.grey.shade200,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      setState(() => selectedPaymentMethod = method['id']);
                    },
                    borderRadius: BorderRadius.circular(12.r),
                    child: Padding(
                      padding: EdgeInsets.all(14.w),
                      child: Row(
                        children: [
                          Container(
                            width: 24.w,
                            height: 24.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? AppColors.primary : Colors.grey.shade300,
                                width: 2,
                              ),
                              color: isSelected ? AppColors.primary : Colors.transparent,
                            ),
                            child: isSelected
                                ? Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 14.sp,
                                  )
                                : null,
                          ),
                          SizedBox(width: 12.w),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                method['title']!,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                method['description']!,
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),

            SizedBox(height: 12.h),

            // بيانات الفيزا (تظهر فقط عند اختيار الدفع بالفيزا)
            if (selectedPaymentMethod == 'visa')
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'بيانات بطاقة الائتمان',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    // رقم الكارت
                    TextField(
                      controller: cardNumberController,
                      keyboardType: TextInputType.number,
                      textDirection: TextDirection.ltr,
                      maxLength: 19,
                      onChanged: (value) {
                        // تنسيق رقم الكارت (XXXX XXXX XXXX XXXX)
                        String cleaned = value.replaceAll(' ', '');
                        String formatted = '';
                        for (int i = 0; i < cleaned.length; i++) {
                          if (i > 0 && i % 4 == 0) {
                            formatted += ' ';
                          }
                          formatted += cleaned[i];
                        }
                        cardNumberController.value = cardNumberController.value.copyWith(
                          text: formatted,
                          selection: TextSelection.fromPosition(
                            TextPosition(offset: formatted.length),
                          ),
                        );
                      },
                      decoration: InputDecoration(
                        hintText: 'XXXX XXXX XXXX XXXX',
                        hintStyle: TextStyle(color: Colors.grey.shade400),
                        labelText: 'رقم الكارت',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: AppColors.primary, width: 2),
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    // اسم صاحب الكارت
                    TextField(
                      controller: cardHolderController,
                      textDirection: TextDirection.rtl,
                      decoration: InputDecoration(
                        hintText: 'اسم صاحب الكارت',
                        hintStyle: TextStyle(color: Colors.grey.shade400),
                        labelText: 'اسم صاحب الكارت',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: Colors.grey.shade200),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.r),
                          borderSide: BorderSide(color: AppColors.primary, width: 2),
                        ),
                      ),
                    ),
                    SizedBox(height: 12.h),
                    // الصلاحية و CVV
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: expiryController,
                            keyboardType: TextInputType.text,
                            textDirection: TextDirection.ltr,
                            maxLength: 5,
                            onChanged: (value) {
                              // تنسيق الصلاحية (MM/YY)
                              String cleaned = value.replaceAll('/', '');
                              if (cleaned.length >= 2) {
                                String formatted = '${cleaned.substring(0, 2)}/${cleaned.substring(2)}';
                                expiryController.value = expiryController.value.copyWith(
                                  text: formatted,
                                  selection: TextSelection.fromPosition(
                                    TextPosition(offset: formatted.length),
                                  ),
                                );
                              }
                            },
                            decoration: InputDecoration(
                              hintText: 'MM/YY',
                              hintStyle: TextStyle(color: Colors.grey.shade400),
                              labelText: 'الصلاحية',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                                borderSide: BorderSide(color: Colors.grey.shade200),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                                borderSide: BorderSide(color: Colors.grey.shade200),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                                borderSide: BorderSide(color: AppColors.primary, width: 2),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: TextField(
                            controller: cvvController,
                            keyboardType: TextInputType.number,
                            textDirection: TextDirection.ltr,
                            maxLength: 3,
                            obscureText: true,
                            decoration: InputDecoration(
                              hintText: '***',
                              hintStyle: TextStyle(color: Colors.grey.shade400),
                              labelText: 'CVV',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                                borderSide: BorderSide(color: Colors.grey.shade200),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                                borderSide: BorderSide(color: Colors.grey.shade200),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.r),
                                borderSide: BorderSide(color: AppColors.primary, width: 2),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16.h),
                  ],
                ),
              ),

            // ملاحظات إضافية
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              child: Text(
                'ملاحظات إضافية (اختياري)',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Container(
              margin: EdgeInsets.symmetric(horizontal: 16.w),
              child: TextField(
                controller: notesController,
                textDirection: TextDirection.rtl,
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: 'أضف أي ملاحظات حول طلبك...',
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide(color: AppColors.primary, width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
            ),

            SizedBox(height: 24.h),

            // زر التأكيد
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              child: SizedBox(
                width: double.infinity,
                height: 50.h,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  onPressed: _confirmOrder,
                  child: Text(
                    'تأكيد وإتمام الطلب',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveOrder(String orderNumber) async {
    final List<OrderItem> orderItems = [];
    
    // تحويل منتجات السلة إلى عناصر الطلب
    for (var cartItem in widget.cartModel.items) {
      orderItems.add(
        OrderItem(
          product: cartItem.product,
          quantity: cartItem.quantity,
          price: cartItem.product.price,
        ),
      );
    }
    
    // إنشاء الطلب
    final order = Order(
      orderId: '#$orderNumber',
      date: DateTime.now(),
      items: orderItems,
      total: widget.cartModel.total,
      status: 'قيد المعالجة',
      paymentMethod: selectedPaymentMethod == 'cash' ? 'عند الاستلام' : 'فيزا',
      address: selectedAddress ?? 'عنوان لم يتم تحديده',
    );
    
    // حفظ الطلب (و Hive autoمياً)
    await _ordersModel.addOrder(order);
  }
}
