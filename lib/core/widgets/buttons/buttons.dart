import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

void openLanguageSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.transparent,
    builder: (context) => const LanguageContainer(),
  );
}

Widget buildLangIcon(BuildContext context) {
  final locale = Localizations.localeOf(context).languageCode;

  switch (locale) {
    case 'uz':
      return AppIcon.uzb;
    case 'en':
      return AppIcon.en;
    default:
      return AppIcon.ru;
  }
}

class Button extends StatefulWidget {
  final double? width;
  final String txt;
  final VoidCallback onTap;

  const Button({super.key, required this.txt, required this.onTap, this.width});

  @override
  State<Button> createState() => _ButtonState();
}

class _ButtonState extends State<Button> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width ?? AppDimens.d303,
      height: 60,
      child: ElevatedButton(
        onPressed: widget.onTap,
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(AppColors.green),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadiusGeometry.circular(15),
            ),
          ),
        ),
        child: Text(widget.txt, style: AppTextStyle.heading2White),
      ),
    );
  }
}

class BackButtonAppBar extends StatelessWidget {
  const BackButtonAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.back(),
      child: Padding(
        padding: AppDimens.oLeftP12,
        child: Card(
          elevation: 8,
          shape: AppShape.circle,
          color: AppColors.white,
          child: const Center(child: AppIcon.back),
        ),
      ),
    );
  }
}
