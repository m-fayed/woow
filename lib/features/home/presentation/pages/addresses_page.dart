import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_shopppe/core/theme/app_colors.dart';
import 'package:flutter_shopppe/core/database/hive_service.dart';

class AddressesPage extends StatefulWidget {
  const AddressesPage({super.key});

  @override
  State<AddressesPage> createState() => _AddressesPageState();
}

class _AddressesPageState extends State<AddressesPage> {
  late List<Address> addresses;
  final HiveService _hiveService = HiveService();

  @override
  void initState() {
    super.initState();
    addresses = [];
    _loadAddressesFromHive();
  }

  /// تحميل العناوين من Hive
  void _loadAddressesFromHive() {
    final addressesJson = _hiveService.getAddresses();
    
    if (addressesJson.isEmpty) {
      // العناوين الافتراضية إذا لم تكن هناك عناوين محفوظة
      addresses = [
        Address(
          id: 1,
          title: 'المنزل',
          address: 'شارع النيل، مصر الجديدة، القاهرة',
          phone: '01234567890',
          isDefault: true,
        ),
        Address(
          id: 2,
          title: 'العمل',
          address: 'الدقي، الجيزة، مصر',
          phone: '01012345678',
          isDefault: false,
        ),
      ];
      _saveAddressesToHive();
    } else {
      addresses = addressesJson
          .map((json) => Address.fromJson(Map<String, dynamic>.from(json)))
          .toList();
    }
    
    setState(() {});
  }

  /// حفظ العناوين في Hive
  Future<void> _saveAddressesToHive() async {
    final addressesJson = addresses.map((addr) => addr.toJson()).toList();
    await _hiveService.saveAddresses(addressesJson);
  }

  void _showAddressDialog() {
    showDialog(
      context: context,
      builder: (context) {
        String titleText = '';
        String addressText = '';
        String phoneText = '';

        return AlertDialog(
          title: Text(
            'إضافة عنوان جديد',
            style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: InputDecoration(
                  labelText: 'عنوان العنوان (منزل، عمل، إلخ)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                onChanged: (value) => titleText = value,
              ),
              SizedBox(height: 12.h),
              TextField(
                decoration: InputDecoration(
                  labelText: 'العنوان',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                maxLines: 2,
                onChanged: (value) => addressText = value,
              ),
              SizedBox(height: 12.h),
              TextField(
                decoration: InputDecoration(
                  labelText: 'رقم الهاتف',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                onChanged: (value) => phoneText = value,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleText.isNotEmpty && addressText.isNotEmpty && phoneText.isNotEmpty) {
                  setState(() {
                    addresses.add(
                      Address(
                        id: addresses.length + 1,
                        title: titleText,
                        address: addressText,
                        phone: phoneText,
                        isDefault: false,
                      ),
                    );
                  });
                  _saveAddressesToHive();
                  Navigator.pop(context);
                }
              },
              child: const Text('إضافة'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.5,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'عناويني',
          style: TextStyle(
            fontSize: 22.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.getTextPrimaryColor(context),
          ),
        ),
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(16.w),
        itemCount: addresses.length,
        itemBuilder: (context, index) {
          final address = addresses[index];
          return AddressCard(
            address: address,
            onDelete: () async {
              setState(() => addresses.removeAt(index));
              await _saveAddressesToHive();
            },
            onSetDefault: () async {
              setState(() {
                for (var addr in addresses) {
                  addr.isDefault = false;
                }
                address.isDefault = true;
              });
              await _saveAddressesToHive();
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: _showAddressDialog,
        child: Icon(Icons.add, color: AppColors.getTextPrimaryColor(context)),
      ),
    );
  }
}

class Address {
  final int id;
  final String title;
  final String address;
  final String phone;
  bool isDefault;

  Address({
    required this.id,
    required this.title,
    required this.address,
    required this.phone,
    required this.isDefault,
  });

  /// تحويل إلى JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'address': address,
      'phone': phone,
      'isDefault': isDefault,
    };
  }

  /// إنشاء من JSON
  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['id'] as int,
      title: json['title'] as String,
      address: json['address'] as String,
      phone: json['phone'] as String,
      isDefault: json['isDefault'] as bool,
    );
  }
}

class AddressCard extends StatelessWidget {
  final Address address;
  final VoidCallback onDelete;
  final VoidCallback onSetDefault;

  const AddressCard({
    super.key,
    required this.address,
    required this.onDelete,
    required this.onSetDefault,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900 : Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: address.isDefault ? AppColors.primary : (isDark ? Colors.grey.shade700 : Colors.grey.shade200),
          width: address.isDefault ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    address.title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.getTextPrimaryColor(context),
                    ),
                  ),
                  if (address.isDefault)
                    Container(
                      margin: EdgeInsets.only(right: 8.w),
                      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Text(
                        'افتراضي',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            address.address,
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            address.phone,
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              if (!address.isDefault)
                Expanded(
                  child: OutlinedButton(
                    onPressed: onSetDefault,
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                    child: Text(
                      'اجعله افتراضياً',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                ),
              if (!address.isDefault) SizedBox(width: 8.w),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onDelete,
                  icon: Icon(Icons.delete_outline, size: 16.sp),
                  label: Text(
                    'حذف',
                    style: TextStyle(fontSize: 12.sp),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.error),
                    foregroundColor: AppColors.error,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
