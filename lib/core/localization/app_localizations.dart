import 'package:flutter/material.dart';
import 'package:flutter_shopppe/core/localization/app_strings.dart';
import 'package:flutter_shopppe/features/home/data/models/language_model.dart';

class AppLocalizations {
  static LanguageModel get _languageModel => LanguageModel();

  /// ترجمة مع BuildContext (أفضل طريقة)
  static String translateWithContext(BuildContext context, String key) {
    final locale = Localizations.localeOf(context);
    final language = locale.languageCode == 'ar' ? 'ar' : 'en';
    return AppStrings.getTranslation(key, language);
  }

  /// ترجمة بدون BuildContext (تستخدم LanguageModel مباشرة)
  static String translate(String key) {
    return AppStrings.getTranslation(key, _languageModel.currentLanguage);
  }

  static Locale getLocale() {
    if (_languageModel.currentLanguage == 'ar') {
      return const Locale('ar', 'SA');
    } else {
      return const Locale('en', 'US');
    }
  }

  static bool get isRTL => _languageModel.currentLanguage == 'ar';
  
  static bool isRTLWithContext(BuildContext context) {
    final locale = Localizations.localeOf(context);
    return locale.languageCode == 'ar';
  }
}
