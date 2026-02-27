import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_shopppe/core/constants/app_constants.dart';
import 'package:flutter_shopppe/core/database/hive_service.dart';
import 'package:flutter_shopppe/core/localization/app_localizations.dart';
import 'package:flutter_shopppe/core/notification/firebase_notification_service.dart';
import 'package:flutter_shopppe/core/theme/app_theme.dart';
import 'package:flutter_shopppe/core/routes/app_routes.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_shopppe/core/di/injection.dart';
import 'package:flutter_shopppe/features/home/data/models/theme_model.dart';
import 'package:flutter_shopppe/features/home/data/models/language_model.dart';
import 'package:flutter_shopppe/features/home/data/models/orders_model.dart';
import 'package:flutter_shopppe/features/home/data/models/cart_model.dart';
import 'package:flutter_shopppe/features/home/data/models/favorites_model.dart';
import 'package:flutter_shopppe/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_shopppe/features/home/presentation/pages/splash_screen.dart';

import 'package:flutter_shopppe/features/home/data/models/notifications_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // تهيئة Hive (يجب أولاً قبل أي شيء)
  final hiveService = HiveService();
  await hiveService.initialize();
  
  // تهيئة Language و Theme Models (لجلب البيانات المحفوظة)
  final languageModel = LanguageModel();
  final themeModel = ThemeModel();
  await languageModel.initialize();
  await themeModel.initialize();

  // تحميل بيانات السلة والمفضلة والطلبات والإشعارات من Hive
  final cartModel = CartModel();
  final favoritesModel = FavoritesModel();
  final ordersModel = OrdersModel();
  final notificationsModel = NotificationsModel();
  
  await cartModel.loadFromHive();
  await favoritesModel.loadFromHive();
  await ordersModel.loadFromHive();
  await notificationsModel.loadFromHive();
  
  await Firebase.initializeApp();
  
  // تهيئة Firebase Notification Service
  await FirebaseNotificationService().initialize();

  // Initialize Dependency Injection
  await configureDependencies();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late ThemeModel _themeModel;
  late LanguageModel _languageModel;

  @override
  void initState() {
    super.initState();
    _themeModel = ThemeModel();
    _themeModel.addListener(_onThemeChanged);
    
    _languageModel = LanguageModel();
    _languageModel.addListener(_onLanguageChanged);
  }

  void _onThemeChanged() {
    setState(() {});
  }

  void _onLanguageChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _themeModel.removeListener(_onThemeChanged);
    _languageModel.removeListener(_onLanguageChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      builder: (context, child) {
        return BlocProvider(
          create: (context) => AuthBloc(),
          child: MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: _themeModel.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            // الـ locale تتحدث مع اللغة الحالية
            locale: _languageModel.currentLanguage == 'ar' 
              ? const Locale('ar', 'SA')
              : const Locale('en', 'US'),
            supportedLocales: const [
              Locale('ar', 'SA'),
              Locale('en', 'US'),
            ],
           localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            onGenerateRoute: AppRoutes.generateRoute,
            home: const SplashScreen(),
          ),
        );
      },
    );
  }
}