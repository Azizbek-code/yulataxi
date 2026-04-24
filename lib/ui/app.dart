import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class YulaTaxi extends StatelessWidget {
  const YulaTaxi({super.key});

  @override
  Widget build(BuildContext context) {
    final localeController = Get.find<LocaleController>();

    return GetMaterialApp(
      // showPerformanceOverlay: true,
      builder: EasyLoading.init(),

      localizationsDelegates: L10n.localizationsDelegates,
      supportedLocales: L10n.supportedLocales,
      locale: localeController.locale,

      debugShowCheckedModeBanner: false,
      initialRoute: RoutePath.splash,
      getPages: AppRouter.pages,
    );
  }
}
