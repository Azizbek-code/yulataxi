import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';


class LanguageContainer extends StatelessWidget {
  const LanguageContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppDimens.d303,
      width: double.infinity,
      padding: AppDimens.p20,
      decoration: BoxDecoration(
        color: AppColors.white.withOpacity(0.9),
        borderRadius: const BorderRadius.vertical(top: AppDimens.r30),
      ),
      child: Column(
        children: [
          Text(context.l10n!.language, style: AppTextStyle.forAppBar),
          IconButton(
            icon: AppIcon.uzb,
            onPressed: () {
              Get.find<LocaleController>().changeLocale('uz');
              AppRouter.back;
            },
          ),
          IconButton(
            icon: AppIcon.ru,
            onPressed: () {
              Get.find<LocaleController>().changeLocale('ru');
              AppRouter.back;
            },
          ),
          IconButton(
            icon: AppIcon.en,
            onPressed: () {
              Get.find<LocaleController>().changeLocale('en');
              AppRouter.back;
            },
          ),
        ],
      ),
    );
  }
}
