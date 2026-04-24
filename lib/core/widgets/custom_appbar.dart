import 'package:get/get.dart';
import 'package:yula/core/all_file_path/all_file_path.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Color? color;
  final Widget? leading;
  final Widget? title;
  final PreferredSizeWidget? bottom;
  final List<Widget>? action;
  const CustomAppBar({
    super.key,
    this.leading,
    this.title,
    this.action,
    this.color,
    this.bottom,
  });
  @override
  Widget build(BuildContext context) {
    return AppBar(
      bottom: bottom,
      elevation: 0,
      centerTitle: true,
      backgroundColor: color ?? AppColors.transparent,
      surfaceTintColor: AppColors.transparent,
      actions: action,
      leading:
          leading ??
          IconButton(onPressed: () => Get.back(), icon: AppIcon.backButton),
      title: title,
    );
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(bottom == null ? kToolbarHeight : kToolbarHeight + 48);
}
