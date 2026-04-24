import 'dart:developer';
import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

String globalL10n = 'uz';

class LocaleController extends GetxController {
  final _storage = GetStorage();

  final Rx<Locale> _locale = const Locale('uz').obs;
  Locale get locale => _locale.value;

  @override
  void onInit() {
    super.onInit();
    _loadSavedLocale();
  }

  void _loadSavedLocale() {
    final savedLang = _storage.read('language') ?? 'uz';
    _locale.value = Locale(savedLang);
  }

  void changeLocale(String languageCode) {
    final newLocale = Locale(languageCode);
    _locale.value = newLocale;
    Get.updateLocale(newLocale);
    _storage.write('language', languageCode);
    globalL10n = languageCode;
    log('✅ Til o\'zgartirildi: $languageCode');
  }

  String get currentLanguageName {
    switch (_locale.value.languageCode) {
      case 'uz':
        globalL10n = "uz";
        return "uz";
      case 'ru':
        globalL10n = "ru";
        return 'ru';
      case 'en':
        globalL10n = "en";
        return 'en';
      default:
        return "ru";
    }
  }

  Widget get currentLanguageFlag {
    switch (_locale.value.languageCode) {
      case 'uz':
        return AppIcon.uzb;
      case 'ru':
        return AppIcon.ru;
      case 'en':
        return AppIcon.en;
      default:
        return AppIcon.ru;
    }
  }
}
